// Bootstrap companion, checked in to allow launch before running codegen.
// Replace with canonical output using dart run build_runner build.
// ignore_for_file: type=lint
part of 'notice_controller.dart';

final noticeControllerProvider = NotifierProvider<NoticeController, NoticeViewState>(
  NoticeController.new,
  name: 'noticeControllerProvider',
);

typedef _$NoticeController = Notifier<NoticeViewState>;
