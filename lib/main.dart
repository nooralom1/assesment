import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/app.dart';
import 'features/notices/data/dio_notice_repository.dart';
import 'features/notices/data/mock_notice_api.dart';
import 'features/notices/domain/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting('bn');
  await initializeDateFormatting('en');
  final prefs = await SharedPreferences.getInstance();
  final adapter = MockNoticeApi(
    loadJson: () => rootBundle.loadString('assets/mock/notices.json'),
    preferences: prefs,
    isOnline: () async {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    },
  );
  final dio = Dio(BaseOptions(baseUrl: 'https://notice101.invalid'));
  dio.httpClientAdapter = adapter;
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: ProviderScope(
        overrides: [
          noticeRepositoryProvider.overrideWithValue(DioNoticeRepository(dio)),
          noticeDebugProvider.overrideWithValue(adapter),
        ],
        child: const NoticeApp(),
      ),
    ),
  );
}
