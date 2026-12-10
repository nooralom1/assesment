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
    final dark = theme.brightness == Brightness.dark;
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
                textColor: colors.primary,
                onPressed: () {
                  controller.retry(failure);
                },
              ),
            ),
          );
      }
    });

    final canMarkAll =
        !view.loading &&
        !view.loadFailed &&
        !view.saving &&
        view.unreadCount > 0;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpace.lg,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.campaign_rounded,
                size: 18,
                color: colors.primary,
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Text(
              'app_name'.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'language'.tr(),
            onPressed: () => context.setLocale(Locale(bn ? 'en' : 'bn')),
            icon: const Icon(Icons.translate_rounded, size: 21),
          ),
          IconButton(
            tooltip: 'theme'.tr(),
            onPressed: () =>
                onThemeChanged(dark ? ThemeMode.light : ThemeMode.dark),
            icon: Icon(
              dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 21,
            ),
          ),
          if (kDebugMode) _DebugMenu(view: view),
          const SizedBox(width: AppSpace.xs),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.xs,
                AppSpace.lg,
                AppSpace.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          'notices'.tr(),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: canMarkAll ? controller.markAll : null,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.md,
                            vertical: AppSpace.xs,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        icon: const Icon(Icons.done_all_rounded, size: 18),
                        label: Text(
                          'mark_all'.tr(),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.sm),
                  _HeroBanner(view: view),
                  const SizedBox(height: AppSpace.md),
                  _FilterBar(
                    selected: view.filter,
                    unreadCount: view.loading || view.loadFailed
                        ? null
                        : view.unreadCount,
                    onSelect: controller.selectFilter,
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: colors.primary,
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
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.xs,
          AppSpace.lg,
          AppSpace.xl,
        ),
        itemCount: 6,
        itemBuilder: (_, index) => _SkeletonCard(index: index),
      );
    }
    if (view.loadFailed) {
      return _EmptyPanel(
        icon: Icons.cloud_off_rounded,
        title: 'load_failed',
        description: 'check_connection',
        error: true,
        onRetry: controller.refresh,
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
          onTap: () => controller.toggleNotice(notice),
        );
      },
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.view});
  final NoticeViewState view;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final countText = view.loading || view.loadFailed
        ? '—'
        : _number(context, view.unreadCount);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: dark
              ? [const Color(0xFF0E5369), const Color(0xFF092E3B)]
              : [colors.primary, colors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpace.radius),
        border: dark
            ? Border.all(color: colors.primary.withValues(alpha: 0.28))
            : null,
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: dark ? 0.14 : 0.24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: 14,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'stay_informed'.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'school_updates'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontWeight: FontWeight.w500,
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
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Container(
                key: ValueKey(countText),
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: dark
                      ? Colors.white.withValues(alpha: 0.14)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: dark
                      ? Border.all(color: Colors.white.withValues(alpha: 0.22))
                      : null,
                ),
                child: Text(
                  countText,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: dark
                        ? const Color(0xFFA5F3FC)
                        : const Color(0xFF087E9A),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.unreadCount,
    required this.onSelect,
  });

  final NoticeFilter selected;
  final int? unreadCount;
  final ValueChanged<NoticeFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in NoticeFilter.values) ...[
            Builder(
              builder: (context) {
                final isSelected = selected == filter;
                final showUnreadBadge =
                    filter == NoticeFilter.unread &&
                    unreadCount != null &&
                    unreadCount! > 0;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpace.sm),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => onSelect(filter),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? colors.primary : colors.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isSelected
                                ? colors.primary
                                : colors.outlineVariant,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'filter_${filter.name}'.tr(),
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: isSelected
                                    ? colors.onPrimary
                                    : colors.onSurface,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                            ),
                            if (showUnreadBadge) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? colors.onPrimary.withValues(alpha: 0.22)
                                      : colors.primaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _number(context, unreadCount!),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: isSelected
                                        ? colors.onPrimary
                                        : colors.onPrimaryContainer,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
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
    final dark = theme.brightness == Brightness.dark;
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

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color: unread ? c.surface : c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpace.radius),
        border: Border.all(
          color: unread
              ? c.primary.withValues(alpha: expanded ? 0.65 : 0.35)
              : c.outlineVariant,
          width: unread ? 1.2 : 1,
        ),
        boxShadow: unread
            ? [
                BoxShadow(
                  color: c.primary.withValues(alpha: dark ? 0.10 : 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: busy ? null : onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (unread) Container(width: 4, color: c.primary),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      unread ? 14 : AppSpace.lg,
                      AppSpace.lg,
                      AppSpace.lg,
                      AppSpace.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: AppSpace.iconTile,
                                  height: AppSpace.iconTile,
                                  decoration: BoxDecoration(
                                    color: unread
                                        ? c.primaryContainer
                                        : c.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    switch (notice.category) {
                                      'classes' => Icons.video_library_rounded,
                                      'exams' => Icons.assignment_rounded,
                                      _ => Icons.campaign_rounded,
                                    },
                                    color: unread
                                        ? c.primary
                                        : c.onSurfaceVariant,
                                    size: 22,
                                  ),
                                ),
                                if (unread)
                                  Positioned(
                                    top: -3,
                                    right: -3,
                                    child: Container(
                                      width: 11,
                                      height: 11,
                                      decoration: BoxDecoration(
                                        color: c.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: c.surface,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(width: AppSpace.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          title,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: unread
                                                    ? FontWeight.w800
                                                    : FontWeight.w500,
                                                color: unread
                                                    ? c.onSurface
                                                    : c.onSurfaceVariant,
                                                height: 1.25,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpace.sm),
                                      AnimatedRotation(
                                        turns: expanded ? 0.5 : 0,
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        child: Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: unread
                                              ? c.primary
                                              : c.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        formattedTime,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: c.onSurfaceVariant,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: unread
                                              ? c.surfaceContainerHighest
                                              : c.surfaceContainerHighest
                                                    .withValues(alpha: 0.6),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          category,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: c.onSurfaceVariant,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: unread
                                              ? c.primaryContainer
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              unread
                                                  ? Icons.fiber_new_rounded
                                                  : Icons.done_all_rounded,
                                              size: 14,
                                              color: unread
                                                  ? c.onPrimaryContainer
                                                  : c.onSurfaceVariant,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              (unread ? 'new' : 'read').tr(),
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: unread
                                                        ? c.onPrimaryContainer
                                                        : c.onSurfaceVariant,
                                                    fontWeight: unread
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          child: expanded
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: AppSpace.md),
                                    Divider(height: 1, color: c.outlineVariant),
                                    const SizedBox(height: AppSpace.md),
                                    Text(
                                      bn ? notice.bodyBn : notice.bodyEn,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: c.onSurface,
                                            height: 1.55,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatefulWidget {
  const _SkeletonCard({required this.index});
  final int index;

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return FadeTransition(
      opacity: Tween<double>(
        begin: 0.45,
        end: 1.0,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: Semantics(
        label: 'loading'.tr(),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpace.md),
          padding: const EdgeInsets.all(AppSpace.lg),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(AppSpace.radius),
            border: Border.all(color: c.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: AppSpace.iconTile,
                height: AppSpace.iconTile,
                decoration: BoxDecoration(
                  color: c.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 14,
                      decoration: BoxDecoration(
                        color: c.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppSpace.sm),
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                    Container(
                      width: widget.index.isEven ? 160 : 120,
                      height: 10,
                      decoration: BoxDecoration(
                        color: c.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppSpace.sm),
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                    Container(
                      width: 72,
                      height: 18,
                      decoration: BoxDecoration(
                        color: c.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
    final bg = error ? c.errorContainer : c.primaryContainer;
    final fg = error ? c.error : c.primary;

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
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bg.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 38,
                    backgroundColor: bg,
                    child: Icon(icon, size: 34, color: fg),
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
                    height: 1.45,
                  ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: AppSpace.lg),
                  FilledButton.icon(
                    onPressed: onRetry,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(
                      'retry'.tr(),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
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
      icon: const Icon(Icons.bug_report_outlined, size: 21),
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
