import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notice_repository.dart';

// The composition root supplies concrete implementations.
final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  throw StateError('NoticeRepository must be provided');
});
final noticeDebugProvider = Provider<NoticeDebug>((ref) {
  throw StateError('NoticeDebug must be provided');
});
