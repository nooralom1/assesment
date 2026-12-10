# Notice 101

A bilingual, single-screen student notice board built on the supplied Flutter starter. This is a mock-only assessment: no backend, credentials or real school data.

## Run locally

Use the latest stable Flutter SDK with Dart 3 (the supplied starter targets Flutter 3.35.7 / Dart 3.9.2 or newer). Android Studio or VS Code and an Android phone/emulator are suitable. Run in the project root:

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format lib test
flutter analyze
flutter test
flutter run
```

Windows PowerShell: `powershell -ExecutionPolicy Bypass -File scripts/setup.ps1`, then `flutter run`.
Linux/macOS: `./scripts/setup.sh`, then `flutter run`.

The `.freezed.dart` and `.g.dart` files must be produced by the above code-generation step before analysis or launch. Do not skip it. The previous starter lockfile was removed; `flutter pub get` creates the new one. Commit the resolved lockfile and generated sources after verifying locally. Dependencies are selected for the starter's Dart 3.9 baseline, not necessarily the newest major releases. An SDK and package registry access were unavailable in the authoring environment, so dependency resolution, Dart formatting, code generation, compilation, analysis and tests are **not yet executed**. Do not treat this as a verified release.

## What is implemented in source

- Notice list with read/unread status, bold unread titles, explicit status text, category filters and unread count.
- Inline expandable card, optimistic single and bulk read updates, rollback, localized snackbar and Retry.
- One write at a time; refresh and repeat taps are blocked during writes. The expanded card remains visible under Unread until collapsed; Mark all read clears expansion.
- Pull to refresh, five-second skeleton loading, empty state, caught-up state and recoverable fetch error.
- Mock Dio adapter with four endpoints, deterministic one-shot errors, in-memory data and persistent read IDs via SharedPreferences.
- English/Bangla localization, theme-based colors/spacing, light/dark mode, GoRouter single route, Freezed domain model and Riverpod annotated controller.
- Three category-filter bonuses; swipe and attachment chips not implemented.

## Architecture / key decisions

```
lib/
  main.dart                         # composition root, mock dependency injection
  core/app.dart                     # router, locale, theme selection
  core/app_theme.dart               # color, spacing and component tokens
  features/notices/
    domain/notice.dart              # Freezed entity
    domain/notice_repository.dart   # repository/debug contracts
    domain/providers.dart           # injectable interfaces
    data/mock_notice_api.dart       # fake HTTP endpoints + local persistence
    data/dio_notice_repository.dart # response mapping / HTTP calls
    presentation/notice_controller.dart # Riverpod state + transaction rollback
    presentation/notices_screen.dart    # screen, cards and state widgets
assets/mock/notices.json            # 12 fictional notices
assets/translations/{en,bn}.json   # user-facing translations
```

The UI depends only on domain interfaces and the controller; concrete data dependencies are supplied in `main.dart`. The mock handles the HTTP-like contract without a network server. The connectivity plugin checks for an available network interface; airplane mode with Wi-Fi off triggers failure. It does not attempt external connectivity probes, so a connected network without actual internet may still be treated as online. Debug controls make failures deterministic. The five-second GET delay follows the mandatory loading requirement; POST saves use 500 ms. The brief has conflicting delay statements. Five original notices are retained; seven fictional notices were added to meet the stated 12. The brief has time-only fields, so the UI displays localized time rather than guessing a publication date. Unread contrast is conveyed by label, icon, font weight and border, not color alone. The suggested cyan palette is adjusted slightly for text contrast.

Successful saves persist all read IDs before updating in-memory flags. Failed saves leave both unchanged. The controller uses a snapshot rollback with serialized writes, so other pending mutations cannot overwrite it. Filters are client-side so the global unread count is always available; the mock also supports the unread GET endpoint.

## How to demonstrate the assessment

Use a **debug build**. The bug icon exposes three test actions:

- Fail next load: immediately refreshes and fails once; Retry succeeds after the five-second skeleton.
- Fail next save: arms one failure. Tap an unread notice or Mark all read; the count immediately changes, rolls back and the snackbar appears. Press Retry.
- Show empty data / Restore mock data: switches the response to an empty list without changing stored read flags. This is a safer equivalent to commenting out the response. To use the literal brief method, temporarily replace the `notices` value in the GET response with `[]`, then restore it.

Turn off mobile data and Wi-Fi (or airplane mode with Wi-Fi off), then pull to refresh. Reconnect and tap Retry. Test persistence by closing and reopening the app after a successful save. Clear app data to reset the initial unread statuses. Tap the translate and theme icons to switch language and theme.

See [device verification and recording checklist](docs/DEVICE_QA.md). The unit tests cover controller transitions, optimistic updates, retry, double-tap protection, mock error handling and persistence using injected dependencies. They are provided but not run here.

## Deliverables and remaining work

The ZIP includes Git history with multiple meaningful commits. Push to your own remote repository after verifying. Real device screenshots and a 30-second recording are **not included**: capture them on one phone after running the app. Flutter analyze must be clean before submission; the result has not been verified here. The lockfile and generated Dart files remain to be generated locally. Review and understand each source file before submitting. If there is more time: add actual widget/integration tests, offline cached list, swipe/undo and attachment chips, accessibility review on small phones and persisted theme selection.

## AI usage log

[All assessment prompts in order](docs/AI_PROMPTS.md). Source was drafted with ChatGPT assistance. No claim is made that a phone/emulator test has been performed.
