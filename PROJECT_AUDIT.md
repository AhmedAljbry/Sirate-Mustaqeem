# Project Audit

Audit date: 2026-11-24  
Project: Sirat-E-Mustaqeem  
Scope: Flutter source, Android build files, declared dependencies, manifests, local database behavior, permissions, and repository hygiene.

This audit is based on static inspection. Runtime verification is tracked in [TEST_REPORT.md](TEST_REPORT.md).

## Prioritized findings

### Release blockers

1. **Release signing used the debug key.** The release build type explicitly selected `signingConfigs.debug`, while a local `key.properties` file existed and the referenced keystore was absent. Release signing now uses a private keystore only when all fields and the file are present; release bundle/APK tasks fail otherwise. The app ID remains `com.devtechnologies.siratemustaqeem`.
2. **Signing properties were tracked by Git.** The properties file is removed from the current working tree and ignored going forward. The old Git history may still contain the previous file; rotate any values that were valid. No release signing file/keystore is currently available for a signed build.
3. **The ignored `lib/src/core/keys.dart` file was missing.** `location_controller.dart` imported it for an unused Google reverse-geocoding request, blocking compilation. The app already uses the `geocoding` plugin for the active location flow, so the unused network call and secret import were removed.
4. **The default widget test was stale.** It expected a counter screen that does not exist in this application. It has been replaced by a splash widget check, focused utility tests, Salah exemption/streak coverage, Tasbih/Azkar/fasting persistence coverage, prayer and Salawat notification preference coverage, unknown-route recovery, and local-backup integrity/restore tests; all 36 tests pass.
5. **The bundled database replacement could erase user data.** It compared the live SQLite file size to the bundled asset and replaced the live file when they differed, restoring Quran favorites only. The database is now treated as a first-install seed. Future bundled content changes need explicit migrations.

### High priority

6. **Android toolchain configuration was obsolete.** The project used AGP 7.1.2, Gradle 7.4, Kotlin 1.6.10, compile SDK 33, target SDK 30, and min SDK 16. It now uses Flutter's plugin DSL, AGP 9.3.1 with built-in Kotlin, Gradle 9.5.0, Java 17 bytecode, and API 36 for compile/target. The built APK reports min SDK 24. Debug build and emulator launch have succeeded.
7. **Location permission failures were mishandled.** Android `deniedForever` was not handled, permission/service failures shared an error code, and platform exceptions could escape the location BLoC. The flow now handles denied, permanently denied, service-disabled, and position-read errors separately.
8. **Prayer reminder setup was fragile.** Timezone retrieval force-unwrapped a nullable result and notification initialization ran before app startup without error handling. Timezone failures now leave the notification service unavailable while allowing the app to start. Prayer-time refresh now schedules repeating prayer alerts, follow-ups, and morning/evening Azkar reminders. Exact scheduling is used only if the user grants exact-alarm access; otherwise reminders use inexact scheduling. Android reboot/package-update receivers and required permissions are declared. Runtime delivery still needs verification with notifications and location enabled.
9. **Network diagnostics could include location URLs in production logs.** Dio request logging is now limited to debug builds.
10. **The app had no language setting or app-wide Arabic RTL localization.** English/Arabic selection, persisted locale, RTL layout, and Arabic UI strings have been added and now pass analysis, tests, and a debug build. Manual RTL/font/device-size review remains open.
11. **The app had no in-app user-data backup.** A local ZIP backup/restore screen now covers persisted Salah, Quran progress/bookmarks, Khatmah/wird, Tasbih definitions and saved current counters, daily Azkar item completions, manually recorded fasting days, Salawat reminder settings, favorites, and selected preferences. It verifies integrity, previews counts, confirms merge/replace, writes an automatic safety copy, and exposes the latest valid safety copy for recovery. Format version 5 accepts versions 1 through 4. Rollback testing with an injected database failure and features whose data is not currently persisted remain outstanding.

### Review still required

- No privacy policy URL or verified Play Data safety answers were found in the project.
- The app sends prayer-time coordinates to `api.aladhan.com`; audio and live-TV endpoints also use third-party services. Store disclosures need to reflect actual releases and permissions.
- The repository has an MIT license, but no asset-level license or attribution files were found for bundled fonts, images, animations, Quran/dua data, or audio. Confirm distribution rights from authoritative sources.
- The application ID and current version (`1.0.0+1`) were preserved. Confirm package ownership and decide the next version code in Play Console.
- Arabic RTL layout, large text, API 36 edge-to-edge behavior, runtime permissions, audio, Qibla sensors, and rebooted prayer notifications require device testing.

## Environment

Flutter 3.50.1 stable and Dart 3.14.0 were verified from the SDK directory supplied by the user. Flutter is not on this shell's `PATH`, but commands work when invoked through the full SDK path. Android SDK 36, Android Studio's JDK 25, Gradle 9.5.0, emulator API 37, and accepted Android licenses are available. Visual Studio is absent; it is only needed for Windows desktop builds, not this Android release.
