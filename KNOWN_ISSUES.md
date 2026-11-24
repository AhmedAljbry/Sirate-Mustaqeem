# Known Issues and Remaining Work

## Required before a signed release

1. A valid release keystore is not configured. `flutter build appbundle --release` is blocked by the explicit signing guard; no AAB was generated. Supply the existing key associated with the Play listing, plus matching private `android/key.properties` values, before building.
2. Confirm package ownership, Play App Signing enrollment, and the correct next `versionCode` in Play Console.

## Store readiness

- A privacy policy and verified Play Data safety declarations are still needed.
- Review data flows: prayer-time coordinates are sent to Aladhan, while audio/live video use third-party hosts.
- Asset redistribution rights for bundled Quran/dua data, audio, fonts, images, and animations have not been verified.
- Store listing text, screenshots, feature graphic, contact details, and content rating still need preparation.

## Functional verification

- Arabic/English localization, persisted language selection, Quran/Salah/Tasbih/Azkar changes, the local fasting tracker, local backup, local prayer/Azkar/Salawat notification scheduling, and the unknown-route recovery page pass `flutter analyze`; all 43 tests pass. The current debug APK, including Tasbih session history and crash recovery, was rebuilt and installed with `adb install -r` on the API 37 emulator, preserving its data. The app launched and the Arabic home screen was visually checked. Notification delivery remains unverified because emulator notification permission is denied.
- The API 37 home and settings screens were visually checked in English and Arabic. The Quran audio screen and its Surah/reciter menus were also reviewed; selection text is readable. Permission explainer screens now appear once after the user chooses “Not now”; subsequent launches open the app. The full Quran reader and other screens still need review. Device coverage remains for large text, API 36 edge-to-edge behavior, location permission recovery, Qibla sensor accuracy, audio streaming, and scheduled notifications after reboot.
- Emulator notification delivery was not verified because `POST_NOTIFICATIONS` and location permission are currently denied there. Grant notification access, location, and (for punctual delivery) exact-alarm access in app/device settings to receive scheduled alerts. Android's Force stop action disables alarms until the app is opened again; removing the app from Recents does not normally cancel scheduled local notifications.
- The project contains a short alert tone, not a full recorded Adhan. A full recording must be supplied with redistribution permission before it can replace the tone. Morning/evening Azkar reminders currently run at fixed 06:00 and 18:00 local time.
- A timezone/platform setup failure leaves the app able to start but notification scheduling unavailable until initialization succeeds.
- Salawat/Tasbih reminders are optional, run only between 08:00 and 20:00, and use the interval selected by the user. Their interval is presented as a personal reminder setting, not a prescribed religious time. Notification channel names/descriptions follow the selected app language. The Adhan alert uses Android's alarm audio stream. The app cannot override a muted alarm-volume slider or force the system volume higher. Do Not Disturb bypass requires a separate user grant in Android settings; without it, DND may silence the alert. Notification firing still needs testing on a permission-enabled device.
- The project has automated tests for Tasbih history/crash recovery and backup validation, Salah daily-summary/exemption/streak/goal handling, Azkar and fasting date handling, reminder preferences, archive integrity, restore, and service-level rollback. Backup compatibility now includes version 7 and Zakat records. The rollback test uses an in-memory DB fake; real SQLite/device coverage remains open. Flutter's SVG loader emits a non-fatal warning for a `<style>` element in the splash SVG during the widget test.
- The app backs up locally persisted Salah history/goals/settings, Quran bookmarks and progress, Khatmah/wird state, Tasbih definitions/current counters/session history, daily Azkar completions, explicitly recorded fasting days, Zakat calculation history, Salawat reminder preferences, dua/Hadith favorites, and whitelisted app preferences. Prescribed Azkar repeat counts and generic goals/achievements are not yet persisted.
- Existing databases are no longer replaced from the bundled asset. Future content/schema updates need an explicit, user-data-preserving migration.

## Environment

Flutter 3.50.1 / Dart 3.14.0 are installed in the SDK directory supplied by the user. Android SDK 36 and an API 37 emulator were available. Flutter and Dart are not on this shell's `PATH`; invoke them through the full SDK path or reopen Codex after updating the user PATH to include the SDK's `bin` directory.
