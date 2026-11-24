# Development Report

Date: 2026-11-24  
Branch: `codex/production-modernization`  
Application ID: `com.devtechnologies.siratemustaqeem`

## Starting condition and safety

The checkout already contained extensive uncommitted work. It was preserved. A timestamped pre-modernization project ZIP and manifest were created and verified before this modernization branch's edits. The snapshot includes the working-tree files recorded in its manifest, but excludes Git internals, generated caches/build output, and private signing material. See [BACKUP_RESTORE_GUIDE.md](BACKUP_RESTORE_GUIDE.md) for recovery steps and paths.

The source has been audited for Android configuration, location and notification error paths, bundled database replacement, Arabic localization, Quran data flow, and backup scope. See [PROJECT_AUDIT.md](PROJECT_AUDIT.md) and [DATABASE_INVENTORY.md](DATABASE_INVENTORY.md).

## Implemented so far

- Preserved existing package identity, moved Android build configuration to the current Flutter plugin setup, set API 36 compile/target and Java 17 bytecode, and made release signing fail closed when the private key is missing.
- Added Arabic/English locale selection and RTL-aware app localization.
- Improved location and notification failure handling; limited request logging to debug builds.
- Added AlQuran Cloud-backed Quran page reading, reciter selection/audio, bookmarks/search, and a persisted daily page-based Wird/Khatmah flow.
- Added local Salah records, goals, and `not_applicable` support with a data-preserving table migration; added a home card using saved Salah/Wird state.
- Centralized prayer-day summaries and applied them consistently to daily progress, calendar colors/month summaries, streaks, achievements, goals, and per-prayer analytics. Unrecorded prayers remain unknown; explicit exemption-only days are neutral and neither counted as completed days nor used to break streaks. The home Salah summary now reloads after returning from the tracker.
- Added the saved Tasbih counter to the home worship card. The card opens Tasbih and reloads its actual saved counter when returning; it does not present that counter as daily history.
- Added a local Tasbih history screen with daily and monthly totals and recent completed, partial, reset, or interrupted sessions. Repetitions save transactionally with the current counter; each history row keeps a Tasbih name snapshot.
- Added explicit daily Azkar item-completion buttons, undo, chapter progress, a home summary based on saved completion records, and local date-based SQLite persistence.
- Added local ZIP backup/restore with integrity validation, preview, merge/replace confirmation, safety recovery, and compatibility with backup format versions 1 through 7. Version 6 includes Tasbih session history and version 7 includes Zakat calculation history; replacing from older versions preserves records introduced later.
- Persisted the current count for each Tasbih locally. It restores when reopening the Tasbih, is included in backup format version 2, is removed when its Tasbih is deleted, and is clamped safely if its target changes.
- Added Azkar completion records to backup format version 3 with strict date/id validation.
- Added a local fasting tracker with explicit user-entered days, types, optional notes, and an annual/month calendar. Backup format version 4 includes these records; older replace imports preserve them.
- Added a configurable Zakat estimate with user-entered market prices, selectable gold/silver nisab bases, local calculation history, and backup format version 7. The screen labels the result as an estimate because the rulings differ.
- Added optional repeating Tasbih/Salawat reminders in the unified bilingual settings card. The user chooses 1, 2, 3, 4, or 6 hours; local reminders run 08:00–20:00. The app labels this as a personal schedule rather than a prescribed religious interval. Backup version 5 stores the chosen reminder settings.
- Local notification channel names and descriptions follow the selected app language for Adhan, prayer follow-ups, morning/evening Azkar, and recurring Tasbih/Salawat reminders. Language-specific Android channel IDs let Android show the selected language after a language change; old unused channel entries may remain in system settings.
- Prayer alerts use Android's alarm audio usage and can request Do Not Disturb policy access through Android Settings. The app never changes system volume; audibility depends on the device alarm volume and Android's channel/permission settings.
- Wired prayer-time refresh to actual local alarm scheduling: repeating prayer alerts use the bundled notification tone and expandable mosque image, each prayer gets a gentle 30-minute follow-up, and morning/evening Azkar reminders repeat at 06:00 and 18:00. Exact alarms are requested through the notification flow, with Android inexact fallback.
- Added OS permission refresh on app startup/resume, notification-tap routing to Azkar/prayer screens, and skip-to-tomorrow behavior for the current day's reminder after a performed prayer is recorded.
- Added inventory, audit, test, backup, and release documentation.
- Unknown named routes now show a localized recovery screen with a Home action instead of throwing a route exception.
- The home notification bell stays visible over the expanded or collapsed header and opens the unified preferences tab. Language, theme, notification, location, Adhan, and Salawat controls appear before general settings links. Removed the inactive project-support entry because no verified destination was configured, and corrected the review destination label to Google Play.

## Database and dependencies

The `tasbih_progress`, `tasbih_sessions`, `azkar_completion_records`, and `fasting_records` tables are created with `CREATE TABLE IF NOT EXISTS`; app startup marks unfinished Tasbih sessions interrupted without replacing existing Quran, Tasbih, or user data. Backup archive dependencies include `archive`, `file_picker`, and `crypto`. Other dependency/toolchain changes are described in [IMPROVEMENTS.md](IMPROVEMENTS.md).

## Validation

- `flutter analyze`: passed, no issues.
- `flutter test --no-pub`: passed, all 43 tests, including Tasbih session recording and crash recovery, backup versions 1–6, older-backup preservation, route recovery, Salah tracking, reminders, fasting, and rollback behavior.
- Dart formatter check: passed across 257 Dart files, with no formatting changes required.
- `flutter build apk --debug --no-pub`: passed; current APK is at `build/app/outputs/flutter-apk/app-debug.apk`.
- Latest APK installed with `adb install -r` and launched on API 37; app data was preserved. Tapping the always-visible home bell was verified to open Settings, with the language and notification preferences visible first. The home and settings screens were visually reviewed in English and Arabic. The Quran audio Surah and reciter dropdown menus were checked after fixing their text contrast. Choosing “Not now” persists the permission explainer dismissal so it does not block later launches. Notification delivery could not be runtime-verified because notification permission remains denied on the emulator.
- No signed release APK/AAB was built. There is no valid release keystore or `android/key.properties` in this checkout.

See [TEST_REPORT.md](TEST_REPORT.md) for exact results and limits.

## Scope still open

This is an incremental implementation, not completion of every requirement in the master prompt. The full design-system migration and visual screen review remain open. Prescribed Azkar repeat counts and generic goals/achievements are not yet persisted. Zakat history is now stored locally and included in backup version 7. Restore rollback is tested with an in-memory DB fake but still needs real SQLite/device integration. Notification firing after permission grant, exact-alarm behavior, reboot recovery, Arabic RTL/font scaling, API 36 edge-to-edge, offline audio/content, Qibla accuracy, privacy disclosures, and asset licensing need further validation. The bundled sound is a short alert tone, not a full Adhan recording, and no notification can force the system alarm volume above the user's setting. A valid existing Play signing key is required for a signed AAB.

No changes were committed or published.
