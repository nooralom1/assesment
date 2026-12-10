import 'notice.dart';

abstract interface class NoticeRepository {
  Future<List<Notice>> fetch({bool unreadOnly = false});
  Future<void> markRead(String id);
  Future<void> markAllRead();
}

abstract interface class NoticeDebug {
  void failNextLoad();
  void failNextSave();
  void setEmpty(bool value);
  bool get empty;
}
