# Test Report

Run date: 2026-11-24  
Flutter: 3.50.1 stable  
Dart: 3.14.0

## Commands and results

| Check | Result |
|---|---|
| `flutter pub get` | Passed. Added archive, file picker, and SHA-256 support for local user backups. |
| `flutter analyze` | Passed: no issues found after the settings navigation and route recovery changes. |
| `flutter test --no-pub` | Passed: all 43 tests. The SVG loader prints a non-fatal warning for a `<style>` element in the splash SVG. |
| `dart format --output=none --set-exit-if-changed lib test` | Passed: 257 Dart files checked, none required formatting. |
| `flutter build apk --debug --no-pub` | Passed. Generated `build/app/outputs/flutter-apk/app-debug.apk`; the current revision was reinstalled successfully on the emulator. |
| Install and launch on emulator | Passed on API 37. Reinstalled with `adb install -r`, preserving app data; `MainActivity` was the top-resumed activity. Recent logs contained no app crash or Flutter exception. |
| Visual emulator inspection | Inspected the API 37 home and settings screens in English and Arabic. Tapping the home notification bell opened the settings screen, with preferences shown before general links. The Salawat/Tasbih interval and DND explanation are readable in Arabic; the Quran audio Surah and reciter dropdowns were checked after a contrast fix. The Quran reader, full RTL flow, font scaling, and remaining screens still need visual review. |
| Backup and worship tracking tests | Passed: archive integrity/corruption rejection, versions 1–6 compatibility, Tasbih session preview/restore and preservation on older replace imports, Azkar/fasting previews, invalid progress/session rejection, injected-failure rollback, and other worship tracking. |
| Notification runtime delivery | APK launch passed, but delivery could not be verified on the emulator: Android notification and location permissions are denied, so the app cannot post alerts or fetch prayer timings there yet. |
| Release APK/AAB | Not attempted: no valid private release keystore or `android/key.properties` is present. The Gradle release guard intentionally requires both. |

## Premium redesign validation update

After the navigation, service-center, and theme-mode changes on `codex/premium-ui-ux-redesign`:

| Check | Result |
|---|---|
| `flutter analyze` | Passed: no issues found after adding System/Light/Dark theme selection. |
| `flutter test --no-pub --reporter expanded` | Passed: all 53 tests, including the two new Services Center widget tests. |
| Android debug build/install | Debug APK assembled and installed on the API 37 emulator. App startup reached the splash; the emulator/ADB bridge then disconnected before the tab UI could be inspected. |
| Emulator visual QA for this redesign phase | Incomplete. The screenshot from this run showed the splash only; no RTL/LTR or settings/navigation visual check is claimed. |

The 43 tests cover splash artwork, unknown-route recovery, location display normalization, countdown/prayer-time formatting, prayer clock preservation for scheduling, Salah daily-summary and exemption handling, verified streak and weekly-goal calculations, Salawat reminder defaults/persistence/interval validation, Tasbih counter save/reload/reset, completed/partial/crash-interrupted session handling, Azkar completion/undo/date isolation, fasting record save/update/delete and note validation, backup archive creation/integrity rejection, versions 1–6, session preview/restore, preservation of sessions and other newer data on older restores, invalid progress/session rejection, successful restore, and rollback after a simulated later-store failure. The rollback test uses an in-memory DB fake; production SQLite integration, notification delivery on a permission-enabled device, and device-level backup picker flows still need dedicated integration coverage.

## Project backup

The verified project snapshot created before modernization is:

- `C:\Users\aljbr\Documents\GitHub\_Sirat-E-Mustaqeem-backups\Sirat-E-Mustaqeem-2026-11-24_1453_35.zip`
- Manifest: `C:\Users\aljbr\Documents\GitHub\_Sirat-E-Mustaqeem-backups\Sirat-E-Mustaqeem-2026-11-24_1453_35-manifest.json`
- Git tag: `backup/project-2026-11-24`

The archive and manifest were checked for readability and file counts. The snapshot excludes Git internals, generated build/cache files, and private signing material.

## Backup scope and remaining verification

The in-app local backup covers personal data that the current app actually persists: Salah records/goals/settings, Quran bookmarks and reading state, the active daily Khatmah/wird state, Tasbih definitions/counters/session history, daily Azkar item completions, explicitly recorded fasting days, dua favorites, Hadith favorites, Salawat reminder settings, and whitelisted reading/app preferences. It creates a versioned ZIP with a SHA-256 payload digest, supports preview, merge or replace confirmation, writes an app-private safety copy before restore, and provides an action to restore the latest valid safety copy. Format version 3 added Azkar completions, version 4 added fasting, version 5 adds Salawat reminder preferences, and version 6 adds Tasbih session history. Versions 1–5 remain accepted.

The app does not yet persist prescribed Azkar repeat counts, general goals/achievements, or Zakat history, so those are not in the backup. A user backup should not be described as covering data the app does not yet store. Rollback is covered at service level, but not against a real SQLite file on a device.

Prayer alerts now schedule locally, with a 30-minute follow-up per prayer and morning/evening Azkar reminders at 06:00 and 18:00. Optional Salawat/Tasbih reminders use the selected interval between 08:00 and 20:00. Android notification channel labels and descriptions follow the app language. The Android boot/package-update receiver restores alarms. Prayer alerts use Android alarm audio usage, the bundled short notification tone, and an expandable mosque illustration. The app can request explicit Do Not Disturb policy access, but cannot raise the phone's system volume. Exact alarms are requested through notification onboarding/settings; when denied, Android falls back to inexact delivery. The bundled audio is not a full Adhan recording.

Before a Play release, still test Arabic RTL, font scaling, Android 16/API 36 edge-to-edge behavior, permission recovery, offline reading, audio, Qibla, and notification delivery after reboot on devices. Review privacy disclosures and content licenses, then use the existing release signing key to build and inspect a signed AAB.
