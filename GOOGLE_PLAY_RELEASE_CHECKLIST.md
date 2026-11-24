# Google Play Release Checklist

Status recorded: 2026-11-24. The current debug build and automated checks pass; a signed release bundle and Play Console review are still pending.

## Android package and build

- [x] Existing application ID preserved: `com.devtechnologies.siratemustaqeem`.
- [x] Compile and target SDK configured as API 36; APK metadata confirms target 36 and min SDK 24.
- [x] AGP 9.3.1, Gradle 9.5.0, Android built-in Kotlin, and Java 17 bytecode configured.
- [x] Android notification permission and scheduled-notification reboot receiver declarations added.
- [x] Latest debug APK built, installed over the existing app with `adb install -r`, and launched on API 37; existing app data was preserved and `MainActivity` reached the foreground.
- [ ] Complete visual review across app screens, Arabic RTL, font scaling, and themes. An API 37 ADB screenshot of the English home screen was reviewed; its Hijri and Gregorian dates fit on centered lines. Notification image/delivery need permission-enabled device review.
- [ ] Verify final merged manifest, Android 16/API 36 behavior, edge-to-edge layout, back navigation, 16 KB page-size compatibility, and device coverage from a release bundle.

Google Play requires new apps and app updates to target API 36 or higher from 31 August 2026. This project is configured for API 36; Play submission eligibility still depends on a successfully signed and reviewed artifact. [Google Play target API requirements](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en-en)

## Signing and artifacts

- [x] Release no longer falls back to the debug signing key.
- [x] Local `android/key.properties` and keystore paths are ignored; a template is provided.
- [x] Release build guard verified: bundle generation stops when valid signing values and a keystore are absent.
- [ ] Provide the existing private keystore and matching local signing values. Preserve the key associated with any existing Play listing.
- [ ] Verify Play Console app-signing enrollment and package ownership.
- [ ] Run `flutter build appbundle --release` and inspect the signed bundle.
- [ ] Record the final AAB path and checksum after a verified build.
- [ ] Increase `versionCode` before publishing an update.

## App quality

- [x] Dependency resolution succeeded with Flutter 3.50.1 / Dart 3.14.0.
- [x] `flutter analyze` completed with no issues.
- [x] All 36 `flutter test` cases passed, including unknown-route recovery, Tasbih save/reload/reset, Azkar completion/undo/date isolation, backup integrity/version compatibility, successful restore, service-level rollback after a simulated later-store failure, and prayer schedule input preservation.
- [x] Latest debug APK built, installed over the existing app, and launched on API 37.
- [x] Local user backup/restore screen added with preview, merge/replace confirmation, safety copy, and latest safety-copy recovery.
- [ ] Run production SQLite/device integration for restore and rollback; service-level restore and simulated rollback tests already pass.
- [ ] Verify prayer alerts, 30-minute follow-ups, morning/evening Azkar, exact-alarm fallback, notification image/sound, and reboot recovery with app notification/location permissions enabled. Android's Force stop behavior remains an OS limitation.
- [ ] Add historical Tasbih sessions and prescribed Azkar repeat counts/reminders, fasting, general goals/achievements, and Zakat history before claiming those records are tracked or backed up.
- [ ] Test Arabic RTL, large font scaling, small/large phones, themes, permission denial/recovery, offline reading, database persistence, audio, Qibla, and notifications after reboot.
- [ ] Verify prayer calculations and calculation-method settings on representative locations.
- [ ] Confirm approximate notification delivery behavior when exact-alarm access is absent. `SCHEDULE_EXACT_ALARM` is declared and requested from the permission flow; Android falls back to inexact delivery if the user declines.

## Privacy, declarations, and licenses

- [ ] Publish a privacy policy and add its URL to Play Console.
- [ ] Complete Data safety and app-content declarations based on a final network/SDK audit. Prayer-time coordinates are sent to Aladhan; audio/live stream requests use third-party hosts.
- [ ] Confirm whether location is stored, transmitted, or retained by each provider and disclose it accurately.
- [ ] Verify redistribution rights for Quran/dua content, translations, audio, fonts, images, animations, and icons. No asset-level rights file was found in this repository.
- [ ] Generate and review third-party open-source notices; keep the repository's MIT notice intact.
- [ ] Prepare store listing text, screenshots, icon, feature graphic, contact details, and content rating.

## Current release decision

**Not ready to submit.** The debug build and automated checks pass. A valid existing release keystore, signed AAB inspection, visual and physical-device coverage, privacy disclosures, and asset-license verification remain outstanding.
