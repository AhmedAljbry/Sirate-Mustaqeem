# Implemented Improvements

This file records code changes made during the modernization pass. Build and runtime claims are limited to the evidence in [TEST_REPORT.md](TEST_REPORT.md).

## Android and release safety

- Migrated the Android Gradle files to Flutter's plugin DSL.
- Raised compile and target SDK to API 36; the Flutter 3.50.1 debug APK reports minimum SDK 24. Configured Java/Kotlin bytecode for Java 17.
- Updated AGP to 9.3.1 with built-in Kotlin and Gradle to 9.5.0; replaced `jcenter()` with `mavenCentral()`.
- Preserved the existing application ID and version.
- Removed the release-to-debug signing fallback. Release tasks now require a complete local signing configuration and an existing keystore.
- Added a signing template and ignore rules. No valid private release signing configuration is available in this checkout; release builds remain blocked.
- Added Android 13 notification permission and scheduled-notification reboot receivers.

## Reliability and data safety

- Removed an unused Google reverse-geocoding path that depended on a missing, ignored API-key file.
- Reworked location permission handling so denied, permanently denied, disabled-service, and failed-position cases return distinct failures rather than bubbling platform exceptions.
- Changed bundled SQLite handling to seed only new installs, avoiding accidental replacement of a user's live database when its size changes.
- Restricted Dio request logging to debug builds to avoid production log exposure of location-bearing URLs.
- Made notification initialization fail locally instead of preventing the app from starting when timezone/platform setup fails.
- Added an inexact reminder fallback when Android exact-alarm access is unavailable.
- Corrected twelve-hour formatting at midnight.

## Arabic language support

- Added English and Arabic app locales, defaulting to Arabic when the device language is Arabic.
- Added a persisted language selector in Settings and wired Flutter's Material, Cupertino, and widget localizations so Arabic receives RTL layout.
- Localized the app's visible labels, settings, messages, prayer names, search hints, date display, and prayer countdown; Quran surah and juz names use Arabic data in Arabic mode.
- Applied the platform sans-serif font family to Arabic UI text while retaining the app's Quran display fonts.
- Localization changes have been analyzed, tested, and rebuilt with the current checkout; see [TEST_REPORT.md](TEST_REPORT.md) for exact results and remaining device checks.

## Tests and documentation

- Replaced the stale counter test with a splash artwork widget check.
- Added utility tests for city/country labels, coordinate filtering, countdown formatting, and prayer-time formatting.
- Added this audit, test report, Play checklist, known issues, and setup/release guidance.

## Quran reader, audio, and daily wird

- Added AlQuran Cloud access for Quran page text, Arabic audio editions, and ayah/surah audio URLs, retaining the CDN URL as a playback fallback.
- Replaced the Quran settings' fixed reciter list with the live Arabic reciter catalog, with the bundled list available when the API cannot be reached.
- Added a saved daily reading plan with configurable pages per day, estimated days to completion, progress tracking, and a page reader backed by AlQuran Cloud.
- Current Quran and daily wird code passes project analysis/tests and the latest debug APK build; see [TEST_REPORT.md](TEST_REPORT.md).

## Salah tracking and home progress

- Added local Salah records, weekly goals, and a `not_applicable` status using a transactional schema migration that preserves existing records.
- Centralized prayer-day summaries so daily percentages exclude explicitly not-applicable prayers, all-exempted days remain neutral, and unrecorded prayers are never counted as missed. Calendar summaries, badges, streaks, goals, and individual analytics use the same rules.
- Added a home card showing the persisted Salah summary, current Quran daily portion, and saved Tasbih counter. Salah, Tasbih, and Azkar summaries refresh when returning from their respective screens; Tasbih remains a saved current counter, not historical daily activity.
- The existing database is kept local; there is no cloud account or cross-device sync.

## Azkar progress

- Added date-based completion records keyed by chapter and item. The reader requires a direct user action to mark or undo completion; merely opening an Azkar chapter never counts as done.
- Added per-chapter completion progress and a home count based on actual saved daily records.
- Included completion records in backup format version 3 while preserving import support for versions 1 and 2. Added local morning/evening Azkar reminder notifications at 06:00 and 18:00; prescribed Azkar repeat-count metadata and custom Azkar reminder times are still not implemented.

## Fasting and Salawat reminders

- Added an explicit local fasting calendar with Ramadan, make-up, voluntary, vowed, and other record types. Unmarked dates remain unknown and do not count as missed fasts.
- Added optional Tasbih/Salawat reminders every 1, 2, 3, 4, or 6 hours from 08:00 to 20:00. The chosen cadence is described as a personal reminder setting, not a prescribed religious time.
- Prayer notifications use the Android alarm audio stream. Do Not Disturb bypass is optional and requires the user to grant Android notification-policy access; the app cannot change system volume. The bundled sound is a short alert, not a full Adhan recording.
- Settings keep language, appearance, time format, location access, prayer alerts, Do Not Disturb access, and optional dhikr reminders together. Arabic and English content is selected from the same language control.

## Zakat estimate

- Added a local calculator for cash, savings, precious metals, trade stock, collectible receivables, the zakatable share of investments, and user-selected deductible liabilities. Users select a gold/silver nisab basis and enter current prices themselves; no stale market price is presented as live.
- Calculation history is stored locally and included in backup version 7. The screen explains that this is an estimate because fiqh methods differ.

## User backup and restore

- Added a Settings screen for manual local ZIP export and restore, with format version, creation date, SHA-256 integrity validation, a data-count preview, separate merge/replace and final-confirmation steps, automatic app-private safety backups, and recovery of the latest valid safety backup. Versions 2–7 add Tasbih counter and session data, Azkar completions, fasting records, Salawat reminder preferences, and Zakat history. Import supports versions 1 through 7.
- The archive whitelists persisted personal data and preference keys instead of copying the entire database or filesystem; it excludes location and credentials.
- Automated tests cover archive round-trip integrity, corrupted payload rejection, successful service restore, and rollback after an injected failure in a later storage write. The restore/rollback test uses an in-memory DB fake; a populated production SQLite integration test remains outstanding.
- Tasbih counters and sessions, day-keyed Azkar item completions, fasting records, and Zakat calculation history are stored locally and included in user backups. Generic goals/achievements are not yet stored.

## Background prayer and Azkar alerts

- Prayer-time refresh schedules five repeating local prayer alerts with a mosque illustration and the bundled short alert tone, five gentle follow-ups 30 minutes later, and morning/evening Azkar notifications at 06:00 and 18:00.
- Android boot and package-update receivers restore scheduled alarms. Exact-alarm access is requested from the notification flow; if declined, Android's inexact while-idle mode is used.
- The app refreshes OS notification permission on startup/resume, lets notification taps open prayer times or Azkar, and moves the current day's follow-up to tomorrow after a prayer is recorded as performed.
- A full recorded Adhan is not bundled; the existing audio is a short notification tone. A full recording needs an appropriately licensed file. Emulator delivery was not verified because notification and location permissions were denied on the API 37 emulator.

## Dependency note

The timezone package was changed from `flutter_native_timezone` to `flutter_timezone` 5.1.1. The Android compass plugin was moved from the obsolete `motion_sensors` package to `dchs_motion_sensors` 3.0.0. Direct `timezone`, `bloc`, and `vector_math` dependencies are explicitly constrained instead of using `any`.
