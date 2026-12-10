import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notice_repository.dart';

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  throw StateError('NoticeRepository must be provided');
});
final noticeDebugProvider = Provider<NoticeDebug>((ref) {
  throw StateError('NoticeDebug must be provided');
});
