import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/notice.dart';
import '../domain/providers.dart';

part 'notice_controller.g.dart';

enum NoticeFilter { all, unread, exams, classes, general }

class NoticeViewState {
  const NoticeViewState({
    this.notices = const [],
    this.loading = true,
    this.loadFailed = false,
    this.saving = false,
    this.filter = NoticeFilter.all,
    this.expandedId,
    this.failedSave,
  });

  final List<Notice> notices;
  final bool loading, loadFailed, saving;
  final NoticeFilter filter;
  final String? expandedId;
  final SaveAction? failedSave;

  int get unreadCount => notices.where((n) => !n.isRead).length;
  List<Notice> get visible => notices
      .where(
        (n) => switch (filter) {
          NoticeFilter.all => true,
          NoticeFilter.unread => !n.isRead || n.id == expandedId,
          _ => n.category == filter.name,
        },
      )
      .toList();

  NoticeViewState copyWith({
    List<Notice>? notices,
    bool? loading,
    bool? loadFailed,
    bool? saving,
    NoticeFilter? filter,
    String? expandedId,
    bool clearExpanded = false,
    SaveAction? failedSave,
    bool clearFailure = false,
  }) => NoticeViewState(
    notices: notices ?? this.notices,
    loading: loading ?? this.loading,
    loadFailed: loadFailed ?? this.loadFailed,
    saving: saving ?? this.saving,
    filter: filter ?? this.filter,
    expandedId: clearExpanded ? null : expandedId ?? this.expandedId,
    failedSave: clearFailure ? null : failedSave ?? this.failedSave,
  );
}

class SaveAction {
  const SaveAction.single(this.id);
  const SaveAction.all() : id = null;
  final String? id;
}

@Riverpod(keepAlive: true)
class NoticeController extends _$NoticeController {
  bool _disposed = false;

  @override
  NoticeViewState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    // Defer initial fetch until Riverpod has installed the initial state.
    Future<void>.microtask(() async {
      if (!_disposed) await refresh(initial: true);
    });
    return const NoticeViewState();
  }

  Future<void> refresh({bool initial = false}) async {
    if (_disposed || state.saving || (state.loading && !initial)) return;
    state = state.copyWith(
      loading: true,
      loadFailed: false,
      clearExpanded: true,
      clearFailure: true,
    );
    try {
      final notices = await ref.read(noticeRepositoryProvider).fetch();
      if (_disposed) return;
      state = state.copyWith(
        notices: List.unmodifiable(notices),
        loading: false,
      );
    } catch (_) {
      if (_disposed) return;
      state = state.copyWith(loading: false, loadFailed: true);
    }
  }

  void selectFilter(NoticeFilter filter) {
    state = state.copyWith(filter: filter, clearExpanded: true);
  }

  Future<void> toggleNotice(Notice notice) async {
    if (state.saving || state.loading || state.loadFailed) return;
    if (state.expandedId == notice.id) {
      state = state.copyWith(clearExpanded: true);
      return;
    }
    // Read the current state rather than trusting a stale card callback.
    final current = state.notices.where((item) => item.id == notice.id);
    if (current.isEmpty) return;
    state = state.copyWith(expandedId: notice.id);
    if (!current.first.isRead) await _save(SaveAction.single(notice.id));
  }

  Future<void> markAll() => _save(const SaveAction.all());
  Future<void> retry(SaveAction action) => _save(action);

  Future<void> _save(SaveAction action) async {
    if (_disposed || state.saving || state.loading || state.loadFailed) return;
    final before = state.notices;
    final targets = before
        .where((n) => !n.isRead && (action.id == null || n.id == action.id))
        .map((n) => n.id)
        .toSet();
    if (targets.isEmpty) return;
    // Lock all writes and refresh until this transaction settles. This makes
    // snapshot rollback safe even with rapid repeated taps.
    state = state.copyWith(
      saving: true,
      clearExpanded: action.id == null,
      clearFailure: true,
      notices: List.unmodifiable(
        before.map(
          (n) => targets.contains(n.id) ? n.copyWith(isRead: true) : n,
        ),
      ),
    );
    try {
      final repo = ref.read(noticeRepositoryProvider);
      if (action.id == null) {
        await repo.markAllRead();
      } else {
        await repo.markRead(action.id!);
      }
      if (_disposed) return;
      state = state.copyWith(saving: false);
    } catch (_) {
      if (_disposed) return;
      state = state.copyWith(
        notices: before,
        saving: false,
        failedSave: action,
      );
    }
  }
}
