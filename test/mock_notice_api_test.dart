import 'dart:convert';

import 'package:assesment/features/notices/data/dio_notice_repository.dart';
import 'package:assesment/features/notices/data/mock_notice_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  bool online = true;
  final fixture = jsonEncode({
    'notices': [
      {
        'id': 'n_001',
        'category': 'classes',
        'title_en': 'Class',
        'title_bn': 'ক্লাস',
        'body_en': 'Details',
        'body_bn': 'বিস্তারিত',
        'published_at': '09:45:00',
        'is_read': false,
      },
      {
        'id': 'n_002',
        'category': 'general',
        'title_en': 'Holiday',
        'title_bn': 'ছুটি',
        'body_en': 'Details',
        'body_bn': 'বিস্তারিত',
        'published_at': '11:59:59',
        'is_read': true,
      },
    ],
  });
  MockNoticeApi adapter() => MockNoticeApi(
    loadJson: () async => fixture,
    preferences: prefs,
    isOnline: () async => online,
    loadDelay: Duration.zero,
    saveDelay: Duration.zero,
  );
  DioNoticeRepository repository(MockNoticeApi api) {
    final dio = Dio(BaseOptions(baseUrl: 'https://notice101.invalid'));
    dio.httpClientAdapter = api;
    addTearDown(dio.close);
    return DioNoticeRepository(dio);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    online = true;
  });

  test('successful save persists across adapter recreation', () async {
    final repo = repository(adapter());
    expect((await repo.fetch(unreadOnly: true)).length, 1);
    await repo.markRead('n_001');
    expect(await repo.fetch(unreadOnly: true), isEmpty);
    expect(await repository(adapter()).fetch(unreadOnly: true), isEmpty);
  });

  test('failed save does not mutate data; next save succeeds', () async {
    final api = adapter();
    final repo = repository(api);
    api.failNextSave();
    await expectLater(repo.markAllRead(), throwsA(isA<DioException>()));
    expect((await repo.fetch(unreadOnly: true)).length, 1);
    await repo.markAllRead();
    expect(await repo.fetch(unreadOnly: true), isEmpty);
  });

  test('one-shot load failure, empty data, disconnected and retry', () async {
    final api = adapter();
    final repo = repository(api);
    api.failNextLoad();
    await expectLater(repo.fetch(), throwsA(isA<DioException>()));
    expect((await repo.fetch()).length, 2);
    api.setEmpty(true);
    expect(await repo.fetch(), isEmpty);
    api.setEmpty(false);
    online = false;
    await expectLater(repo.fetch(), throwsA(isA<DioException>()));
    online = true;
    expect((await repo.fetch()).length, 2);
  });
}
