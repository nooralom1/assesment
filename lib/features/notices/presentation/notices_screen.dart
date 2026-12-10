import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_theme.dart';
import '../domain/notice.dart';
import '../domain/providers.dart';
import 'notice_controller.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key, required this.onThemeChanged});
  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(noticeControllerProvider);
    final controller = ref.read(noticeControllerProvider.notifier);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bn = context.locale.languageCode == 'bn';
    ref.listen(noticeControllerProvider, (previous, next) {
      final failure = next.failedSave;
      if (failure != null && previous?.failedSave != failure) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('save_failed'.tr()),
              duration: const Duration(seconds: 8),
              action: SnackBarAction(
                label: 'retry'.tr(),
                onPressed: () {
                  controller.retry(failure);
                },
              ),
            ),
          );
      }
    });
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'app_name'.tr(),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'language'.tr(),
            onPressed: () => context.setLocale(Locale(bn ? 'en' : 'bn')),
            icon: const Icon(Icons.translate_rounded),
          ),
          IconButton(
            tooltip: 'theme'.tr(),
            onPressed: () => onThemeChanged(
              theme.brightness == Brightness.dark
                  ? ThemeMode.light
                  : ThemeMode.dark,
            ),
            icon: Icon(
              theme.brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          if (kDebugMode) _DebugMenu(view: view),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.sm,
                AppSpace.lg,
                AppSpace.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'notices'.tr(),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed:
                            view.loading ||
                                view.loadFailed ||
                                view.saving ||
                                view.unreadCount == 0
                            ? null
                            : () {
                                controller.markAll();
                              },
                        child: Text('mark_all'.tr()),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppSpace.radius),
                    ),
                    padding: const EdgeInsets.all(AppSpace.lg),
                    child: Row(
                      children: [
                        Icon(
                          Icons.notifications_active_outlined,
                          color: colors.onPrimaryContainer,
                          size: 28,
                        ),
                        const SizedBox(width: AppSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'stay_informed'.tr(),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: colors.onPrimaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpace.xs),
                              Text(
                                'school_updates'.tr(),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),
                        Semantics(
                          label: 'unread_count'.tr(
                            args: [_number(context, view.unreadCount)],
                          ),
                          excludeSemantics: true,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.md,
                              vertical: AppSpace.sm,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primary,
                              borderRadius: BorderRadius.circular(AppSpace.md),
                            ),
                            child: Text(
                              view.loading || view.loadFailed
                                  ? '—'
                                  : _number(context, view.unreadCount),
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: colors.onPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final filter in NoticeFilter.values)
                          Padding(
                            padding: const EdgeInsets.only(right: AppSpace.sm),
                            child: ChoiceChip(
                              label: Text('filter_${filter.name}'.tr()),
                              selected: view.filter == filter,
                              onSelected: (_) =>
                                  controller.selectFilter(filter),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.refresh,
                child: _body(context, view, controller),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    NoticeViewState view,
    NoticeController controller,
  ) {
    const physics = AlwaysScrollableScrollPhysics();
    if (view.loading) {
      return ListView.builder(
        physics: physics,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
        itemCount: 6,
        itemBuilder: (_, index) => const _SkeletonCard(),
      );
    }
    if (view.loadFailed) {
      return _EmptyPanel(
        icon: Icons.cloud_off_outlined,
        title: 'load_failed',
        description: 'check_connection',
        error: true,
        onRetry: () {
          controller.refresh();
        },
      );
    }
    final notices = view.visible;
    if (notices.isEmpty) {
      final unread = view.filter == NoticeFilter.unread;
      return _EmptyPanel(
        icon: unread ? Icons.task_alt_rounded : Icons.campaign_outlined,
        title: unread ? 'caught_up' : 'no_notices',
        description: unread ? 'caught_up_body' : 'no_notices_body',
      );
    }
    return ListView.separated(
      physics: physics,
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.xs,
        AppSpace.lg,
        AppSpace.xl,
      ),
      itemCount: notices.length,
      separatorBuilder: (_, index) => const SizedBox(height: AppSpace.md),
      itemBuilder: (_, index) {
        final notice = notices[index];
        return _NoticeCard(
          key: ValueKey(notice.id),
          notice: notice,
          expanded: view.expandedId == notice.id,
          busy: view.saving,
          onTap: () {
            controller.toggleNotice(notice);
          },
        );
      },
    );
  }
}

String _number(BuildContext context, int number) =>
    NumberFormat.decimalPattern(context.locale.languageCode).format(number);

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    super.key,
    required this.notice,
    required this.expanded,
    required this.busy,
    required this.onTap,
  });
  final Notice notice;
  final bool expanded, busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final bn = context.locale.languageCode == 'bn';
    final unread = !notice.isRead;
    final time = notice.publishedAt.split(':');
    final formattedTime = time.length >= 2
        ? DateFormat.jm(context.locale.languageCode).format(
            DateTime(
              2026,
              1,
              1,
              int.tryParse(time[0]) ?? 0,
              int.tryParse(time[1]) ?? 0,
            ),
          )
        : notice.publishedAt;
    final category = 'filter_${notice.category}'.tr();
    final title = bn ? notice.titleBn : notice.titleEn;
    return Material(
      color: unread
          ? c.surface
          : Color.alphaBlend(
              c.outlineVariant.withValues(alpha: .13),
              c.surface,
            ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpace.radius),
        side: BorderSide(
          color: unread ? c.primary.withValues(alpha: .4) : c.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: busy ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: AppSpace.iconTile,
                    height: AppSpace.iconTile,
                    decoration: BoxDecoration(
                      color: unread
                          ? c.primaryContainer
                          : c.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppSpace.md),
                    ),
                    child: Icon(switch (notice.category) {
                      'classes' => Icons.video_library_outlined,
                      'exams' => Icons.assignment_outlined,
                      _ => Icons.campaign_outlined,
                    }, color: unread ? c.primary : c.onSurfaceVariant),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: unread
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: unread ? c.onSurface : c.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          '$formattedTime · $category',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: c.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpace.sm),
                        Row(
                          children: [
                            Icon(
                              unread
                                  ? Icons.fiber_new_rounded
                                  : Icons.done_all_rounded,
                              size: 17,
                              color: unread ? c.primary : c.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppSpace.xs),
                            Flexible(
                              child: Text(
                                (unread ? 'new' : 'read').tr(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: unread
                                      ? c.primary
                                      : c.onSurfaceVariant,
                                  fontWeight: unread
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.xs),
                  Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: c.onSurfaceVariant,
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                alignment: Alignment.topCenter,
                child: expanded
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: AppSpace.md),
                          Divider(color: c.outlineVariant),
                          const SizedBox(height: AppSpace.sm),
                          Text(
                            bn ? notice.bodyBn : notice.bodyEn,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.5,
                            ),
                          ),
                        ],
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    Widget block(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: c.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpace.sm),
      ),
    );
    return Semantics(
      label: 'loading'.tr(),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpace.md),
        padding: const EdgeInsets.all(AppSpace.lg),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(AppSpace.radius),
        ),
        child: Row(
          children: [
            block(AppSpace.iconTile, AppSpace.iconTile),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  block(double.infinity, 14),
                  const SizedBox(height: AppSpace.sm),
                  block(130, 10),
                  const SizedBox(height: AppSpace.sm),
                  block(56, 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.icon,
    required this.title,
    required this.description,
    this.error = false,
    this.onRetry,
  });
  final IconData icon;
  final String title, description;
  final bool error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: error
                      ? c.errorContainer
                      : c.primaryContainer,
                  child: Icon(
                    icon,
                    size: 36,
                    color: error ? c.error : c.primary,
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                Text(
                  title.tr(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  description.tr(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: c.onSurfaceVariant,
                  ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: AppSpace.lg),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text('retry'.tr()),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DebugMenu extends ConsumerWidget {
  const _DebugMenu({required this.view});
  final NoticeViewState view;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debug = ref.read(noticeDebugProvider);
    final controller = ref.read(noticeControllerProvider.notifier);
    return PopupMenuButton<String>(
      tooltip: 'debug'.tr(),
      icon: const Icon(Icons.bug_report_outlined),
      enabled: !view.loading && !view.saving,
      onSelected: (value) {
        switch (value) {
          case 'load':
            debug.failNextLoad();
            controller.refresh();
          case 'save':
            debug.failNextSave();
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('fail_armed'.tr())));
          case 'empty':
            debug.setEmpty(!debug.empty);
            controller.refresh();
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'load', child: Text('fail_load'.tr())),
        PopupMenuItem(value: 'save', child: Text('fail_save'.tr())),
        PopupMenuItem(
          value: 'empty',
          child: Text((debug.empty ? 'restore_data' : 'empty_data').tr()),
        ),
      ],
    );
  }
}
