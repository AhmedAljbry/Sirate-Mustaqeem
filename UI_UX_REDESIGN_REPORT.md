# UI/UX Redesign Report

## Screen and action inventory

The inventory covers named routes and screens opened directly from tabs, lists, and dialogs. The existing route identifiers, navigation arguments, preference keys, and data sources define the compatibility baseline.

| Area | Screens and existing actions |
|---|---|
| App shell and home | Splash, location and notification permissions, database error and retry, five tabs, location information, Hijri and Gregorian dates, local clock, prayer countdown and schedule, home section reorder/visibility/reset, service shortcuts, Ayah and Hadith of the Day, Hadith browsing, and worship summaries and links |
| Prayer and Qibla | Prayer timetable, calculation method, school, Hijri adjustment, date offset, time format, notification preferences, Qibla compass and guidance |
| Salah | Today, status recording and editing, calendar and date selection, statistics by period, streaks, goals, achievements, motivation, tracking preferences, history export and deletion |
| Quran | Surah and Juz indexes, text and Mushaf page readers, translations, Tafsir, section and verse navigation, saved position, search, bookmarks, share and copy, reader options, audio index, reciter selection, transport controls, and mini player |
| Wird and Khatmah | Plan setup, pace and duration, daily pages, resume, reading confirmation, catch-up options, plan editing, reset, and completion |
| Tasbih | Dhikr list, counter setup and editing, favorite, delete, count, reset, and session history |
| Azkar | Categories, language selection, chapter selection, reading, repetition counters, and completion tracking |
| Knowledge | Hadith collections and numbering, filter and search, sharing and copy, Dua categories and topics, Names of Allah list and details |
| Fasting and Zakat | Fasting calendar, day status and notes, summaries, Zakat calculation inputs and results, and saved calculation history with edit/delete |
| Services and bookmarks | Service search, categories, favorites, Quran search, and existing bookmark categories and item actions |
| Settings and backup | Theme, language, time format, permissions, notifications and reminders, backup export/restore/history, privacy and support links, sharing, and credits |
| Live TV | Channel selection, inline player, fullscreen, play/pause, retry, and orientation controls |

The main audit findings were the clock taking precedence over the next prayer, repeated worship progress indicators, a full shortcut grid on Home, incomplete coverage in the service catalog, and fixed-size controls or literal colors in several secondary screens.

## Current implementation

- Home now opens with a compact header, the location and dates, and a prayer panel driven by the existing timing state. The panel shows a dedicated unavailable state with access to Prayer Times.
- The worship summary uses existing local prayer, Wird, Tasbih, and Azkar records. The saved Tasbih opens in a quick sheet using the same counter and session persistence as the full screen. The personal progress card opens the existing statistics tab.
- Four service shortcuts are visible on Home. The Services Center includes all 12 original Home destinations, including Live TV, and retains localized search and saved favorites. Home section visibility and order still use the existing saved preferences.
- Daily reading cards keep the original verses, translations, Hadith text, and citations. Long passages expand in place.
- The shared theme supplies light and dark surfaces, typography, tabs, chips, and interaction feedback. Prayer Times, Quran audio and Wird, Salah, Tasbih, Azkar, Qibla, Live TV, and Settings use the updated presentation.
- Home builds its sections as they enter the scroll viewport. The app shell defers other tabs until first use and suspends animations in inactive tabs. Settings continues observing permission and reminder changes at startup.

## Current verification

- The comparison against the original Home catalog found all 12 destinations in the Services Center. All 40 original screen files are present. The diff contains zero file deletions and leaves named routes, assets, database code, network code, notification code, and package manifests intact.
- 54 Flutter tests passed, including the service search, favorites, Live TV route, data restoration, and Tasbih session tests.
- Static analysis reported no issues, and the Git diff passed its whitespace check.
- The Android debug APK built and was installed over the existing emulator app with data retention. Visual review covered Arabic Home in light and dark mode, Services, Settings, Qibla's unavailable state, and the quick Tasbih sheet. The Home reading sections and Settings were also viewed with the emulator font scale set to 1.3 before restoring it.
- An earlier debug launch produced an Android input timeout. After deferring off-screen content, the final build reached Home and opened Services without a new timeout in that run. Debug cold startup remained slow on the emulator.
- Visual review on the emulator reached the prayer fallback because location was unavailable. Full device coverage across screen sizes and orientations, a release build, and frame-rate measurement remain unverified.

## Earlier phase

The premium redesign is underway on `codex/premium-ui-ux-redesign`. The verified pre-redesign snapshot is documented in `BACKUP_RESTORE_GUIDE.md`. The work preserves the existing Quran reader and its Ottoman script path while reorganizing the app shell around five primary destinations.

## Delivered in the earlier phase

- Added centralized semantic colors, light/dark surface tokens, typography, spacing, radii, shadows, icon sizing, motion durations, and status colors in `lib/src/core/design/app_design_system.dart`.
- Rebuilt the shared application theme with Material 3 defaults for cards, app bars, navigation, buttons, fields, dialogs, snackbars, and sheets.
- Replaced the main bottom bar with Home, Quran, My Worship, Services, and Settings. The selected section stays mounted while switching tabs; Quran audio is stopped only when leaving Quran.
- Added a My Worship dashboard that reuses the current locally stored Wird, salah, Tasbih, and Azkar data and links to the existing feature screens.
- Added a searchable Services Center with categories, working routes, direct access to Quran search and bookmarks, adaptive grid columns, and locally persisted service favorites.
- Added a home layout dialog to reorder and show/hide optional services, Ayah, and Hadith sections; preferences are stored locally and the worship tracker stays pinned.
- Added a persisted System/Light/Dark appearance selector while preserving compatibility with saved light/dark theme settings.
- Enabled split-screen sizing and text adaptation, removed the portrait-only orientation lock, and reduced the home header's expanded height.
- Updated the shared card and button components to consume the central theme.

## Earlier validation

- `flutter analyze`: passed with no issues.
- `flutter test --no-pub --reporter expanded`: passed all 53 tests after the final theme and navigation edits.
- `dart format`: applied to the changed Dart files.
- Android debug APK assembled and installed on the connected API 37 emulator. The emulator/ADB bridge disconnected during first-run startup and the last captured screen was still the splash; full on-device screen inspection is therefore not claimed.

## Earlier follow-up list

- Run the full test suite after the final UI edits and test key tap flows on an Android emulator/device in Arabic RTL and English LTR, light/dark themes, landscape, and large text scaling.
- Continue replacing legacy literal colors and per-screen styles in feature screens.
- Review and refine the home screen's prayer card, compact header, and quick actions.
- Review accessibility semantics and reduced-motion behavior across the major screens.
- Build and install a release candidate, inspect screenshots, and update the release checklist with actual device results.

The report intentionally distinguishes the implemented first phase from full-project completion. No release build or device visual review is claimed yet.

## Logo and animated splash extension

- The provided Sirate Mustaqeem mark is now used in Settings and the Flutter splash. Its Arabic and English wordmarks reveal as one composition, with a restrained emerald-and-gold background, soft geometry, and a brief light sweep. Reduced-motion accessibility skips the animation.
- Android launcher icons now use the provided brand artwork at the platform densities, with adaptive icon resources for current Android versions. Native Android launch resources and iOS launch assets use matching brand colors and the same logo.
- Existing initialization, permission prompts, and startup destinations are retained. Existing legacy logo artwork remains in the repository; the README now points to the new brand asset.
- The source image at `C:/Users/aljbr/Downloads/sirate_logo_1.png` was left untouched. Flutter assets include a transparent-background version for themed placement, while app-store icon rasters retain an opaque ivory background and safe margins.
- The changed Flutter splash and Settings files passed analysis. The Android x64 debug APK built and installed on the API 37 emulator with `adb install -r`, preserving app data; the animated Flutter splash, Home transition, and Settings logo were visually reviewed. iOS launch and icon assets were prepared but not built or device-tested on this Windows session.
- The final diff check found no whitespace errors or deleted files. No project backup was created.
