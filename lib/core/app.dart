import 'package:assesment/core/app_theme.dart';
import 'package:assesment/features/notices/presentation/notices_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NoticeApp extends StatefulWidget {
  const NoticeApp({super.key});

  @override
  State<NoticeApp> createState() => _NoticeAppState();
}

class _NoticeAppState extends State<NoticeApp> {
  ThemeMode _mode = ThemeMode.system;
  late final GoRouter _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) =>
            NoticesScreen(onThemeChanged: _changeTheme),
      ),
    ],
  );

  void _changeTheme(ThemeMode mode) => setState(() => _mode = mode);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    onGenerateTitle: (context) => 'app_name'.tr(),
    debugShowCheckedModeBanner: false,
    routerConfig: _router,
    theme: AppTheme.of(Brightness.light),
    darkTheme: AppTheme.of(Brightness.dark),
    themeMode: _mode,
    locale: context.locale,
    supportedLocales: context.supportedLocales,
    localizationsDelegates: context.localizationDelegates,
  );
}
