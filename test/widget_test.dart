import 'dart:convert';
import 'dart:io';

import 'package:assesment/core/app.dart';
import 'package:assesment/features/notices/data/dio_notice_repository.dart';
import 'package:assesment/features/notices/data/mock_notice_api.dart';
import 'package:assesment/features/notices/domain/providers.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SyncFileAssetLoader extends AssetLoader {
  const _SyncFileAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    final file = File('$path/${locale.languageCode}.json');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}

const _sampleJson = {
  'notices': [
    {
      'id': 'n_001',
      'category': 'classes',
      'title_en': 'Class rescheduled',
      'title_bn': 'ক্লাসের সময় পরিবর্তন',
      'body_en': "Tomorrow's Math class moves from 4 PM to 5 PM.",
      'body_bn': 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
      'published_at': '09:45:00',
      'is_read': false,
    },
    {
      'id': 'n_002',
      'category': 'general',
      'title_en': 'Holiday notice',
      'title_bn': 'ছুটির বিজ্ঞপ্তি',
      'body_en': 'Classes will be off on Monday for the national holiday.',
      'body_bn': 'জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে।',
      'published_at': '11:59:59',
      'is_read': true,
    },
  ],
};

Future<(MockNoticeApi, Widget)> _buildTestApp({
  Duration loadDelay = const Duration(milliseconds: 50),
  Duration saveDelay = const Duration(milliseconds: 50),
}) async {
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final adapter = MockNoticeApi(
    loadJson: () async => jsonEncode(_sampleJson),
    preferences: prefs,
    isOnline: () async => true,
    loadDelay: loadDelay,
    saveDelay: saveDelay,
  );
  final dio = Dio(BaseOptions(baseUrl: 'https://notice101.invalid'))
    ..httpClientAdapter = adapter;

  final widget = EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('bn')],
    path: 'assets/translations',
    fallbackLocale: const Locale('en'),
    startLocale: const Locale('en'),
    assetLoader: const _SyncFileAssetLoader(),
    child: ProviderScope(
      overrides: [
        noticeRepositoryProvider.overrideWithValue(DioNoticeRepository(dio)),
        noticeDebugProvider.overrideWithValue(adapter),
      ],
      child: const NoticeApp(),
    ),
  );
  return (adapter, widget);
}

Future<void> _pumpUntilLoaded(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'shows loading skeleton then notices, expands in place and marks read',
    (tester) async {
      final (_, app) = await _buildTestApp();
      await tester.pumpWidget(app);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();

      expect(find.text('Notice 101'), findsOneWidget);
      expect(find.text('Class rescheduled'), findsNothing);

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.text('Class rescheduled'), findsOneWidget);
      expect(find.text('Holiday notice'), findsOneWidget);
      expect(
        find.text("Tomorrow's Math class moves from 4 PM to 5 PM."),
        findsNothing,
      );

      await tester.tap(find.text('Class rescheduled'));
      await tester.pump();
      expect(
        find.text("Tomorrow's Math class moves from 4 PM to 5 PM."),
        findsOneWidget,
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('shows error state with retry and empty state', (tester) async {
    final (adapter, app) = await _buildTestApp();
    adapter.failNextLoad();
    await tester.pumpWidget(app);
    await _pumpUntilLoaded(tester);

    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    adapter.setEmpty(true);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('No notices yet'), findsOneWidget);
  });

  testWidgets('rolls back failed save and shows retry snackbar', (
    tester,
  ) async {
    final (adapter, app) = await _buildTestApp();
    await tester.pumpWidget(app);
    await _pumpUntilLoaded(tester);

    adapter.failNextSave();
    await tester.tap(find.text('Class rescheduled'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(
      find.text("Couldn't mark as read. Please try again."),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });
}
