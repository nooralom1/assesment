import 'dart:async';

import 'package:assesment/features/notices/domain/notice.dart';
import 'package:assesment/features/notices/domain/notice_repository.dart';
import 'package:assesment/features/notices/domain/providers.dart';
import 'package:assesment/features/notices/presentation/notice_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const first = Notice(
  id: 'one',
  category: 'classes',
  titleEn: 'Class',
  titleBn: 'ক্লাস',
  bodyEn: 'Details',
  bodyBn: 'বিস্তারিত',
  publishedAt: '09:45:00',
  isRead: false,
);
const second = Notice(
  id: 'two',
  category: 'exams',
  titleEn: 'Exam',
  titleBn: 'পরীক্ষা',
  bodyEn: 'Details',
  bodyBn: 'বিস্তারিত',
  publishedAt: '10:00:00',
  isRead: false,
);

class FakeRepo implements NoticeRepository {
  bool failLoad = false;
  List<Notice> items = [first, second];
  Completer<void>? pending;
  int calls = 0;
  @override
  Future<List<Notice>> fetch({bool unreadOnly = false}) async {
    if (failLoad) throw StateError('load');
    return items.where((n) => !unreadOnly || !n.isRead).toList();
  }

  @override
  Future<void> markRead(String id) async {
    calls++;
    await pending?.future;
    items = items
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
  }

  @override
  Future<void> markAllRead() async {
    calls++;
    await pending?.future;
    items = items.map((n) => n.copyWith(isRead: true)).toList();
  }
}

void main() {
  late FakeRepo repo;
  late ProviderContainer container;
  late NoticeController controller;
  NoticeViewState view() => container.read(noticeControllerProvider);

  setUp(() {
    repo = FakeRepo();
    container = ProviderContainer(
      overrides: [noticeRepositoryProvider.overrideWithValue(repo)],
    );
    controller = container.read(noticeControllerProvider.notifier);
  });
  tearDown(() => container.dispose());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('initial loading, success and category filter', () async {
    expect(view().loading, isTrue);
    await settle();
    expect(view().unreadCount, 2);
    controller.selectFilter(NoticeFilter.exams);
    expect(view().visible.single.id, 'two');
  });

  test('opens inline, immediately reads and blocks repeated saves', () async {
    await settle();
    repo.pending = Completer<void>();
    controller.selectFilter(NoticeFilter.unread);
    final saving = controller.toggleNotice(first);
    expect(view().unreadCount, 1);
    expect(view().expandedId, 'one');
    expect(view().visible.length, 2);
    await controller.toggleNotice(first);
    await controller.markAll();
    expect(repo.calls, 1);
    repo.pending!.complete();
    await saving;
    await controller.toggleNotice(view().notices.first);
    expect(view().visible.single.id, 'two');
  });

  test('single save failure restores count and Retry succeeds', () async {
    await settle();
    repo.pending = Completer<void>();
    final saving = controller.toggleNotice(first);
    expect(view().unreadCount, 1);
    repo.pending!.completeError(StateError('save'));
    await saving;
    expect(view().unreadCount, 2);
    expect(view().failedSave!.id, first.id);
    repo.pending = null;
    await controller.retry(view().failedSave!);
    expect(view().unreadCount, 1);
    expect(view().failedSave, isNull);
  });

  test('mark all rollback, retry and caught-up filter', () async {
    await settle();
    controller.selectFilter(NoticeFilter.unread);
    repo.pending = Completer<void>();
    final saving = controller.markAll();
    expect(view().unreadCount, 0);
    repo.pending!.completeError(StateError('save'));
    await saving;
    expect(view().unreadCount, 2);
    expect(view().failedSave!.id, isNull);
    repo.pending = null;
    await controller.retry(view().failedSave!);
    expect(view().visible, isEmpty);
  });

  test('fetch error then retry, empty result', () async {
    await settle();
    repo.failLoad = true;
    await controller.refresh();
    expect(view().loadFailed, isTrue);
    repo.failLoad = false;
    repo.items = [];
    await controller.refresh();
    expect(view().loadFailed, isFalse);
    expect(view().notices, isEmpty);
  });
}
