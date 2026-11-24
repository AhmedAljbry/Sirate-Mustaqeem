
<h1 align="center"> <img height='50' alt='icon' src='./assets/logo.png'/>  Sirate Mustaqeem - Quran, Hadith, Prayers, Duas</h1><p align="center">An Islamic companion app with Quran, hadith, azkar, prayer times, Qibla, and Tasbih. Built with Flutter.</p>

The app supports English and Arabic, follows the device language on first launch, and lets users change the language from Settings. Arabic mode applies right-to-left layout throughout the app. Quran features include a page-based daily reading plan, an AlQuran Cloud page reader, selectable Arabic reciters, and ayah/surah audio playback.

![Banner](assets/banner.png)

![Flutter version](https://img.shields.io/badge/Flutter-3.50%20stable-blue) ![Dart version](https://img.shields.io/badge/Dart-3.10%2B-blue) ![Sirate version](https://img.shields.io/badge/Version-1.0.0-green) ![Open Source](https://img.shields.io/badge/Open%20Source-MIT-red?style=flat)

## Development setup

Use the existing checkout. The project requires Dart 3.10.3 or newer and Flutter 3.38.4 or newer. The verified toolchain for this checkout is Flutter 3.50.1 stable with Dart 3.14.0. Android builds use Android SDK 36 and the Gradle wrapper in `android/`; Java/Kotlin app bytecode targets Java 17. The build was verified with Android Studio's JDK 25.

The selected Surah/Juz reader and daily page reader fetch Quran text from [AlQuran Cloud](https://alquran.cloud/api). The bundled Quran package supplies local translations and metadata and remains available as an offline reading fallback. The reciter catalog and streaming audio also use AlQuran Cloud. Reading-plan progress is saved on the device.

From the repository root, run:

```
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run
```

The Android application ID is `com.devtechnologies.siratemustaqeem`. Location is used for prayer-time calculations and Qibla direction. Online prayer-time requests send coordinates to Aladhan over HTTPS. Audio and live streams require network access.

## Android release signing

Release builds require a private keystore and an untracked `android/key.properties` file. Copy `android/key.properties.example` to `android/key.properties`, fill in the local keystore values, and place the keystore in a private location. Never commit the properties file or keystore. The Gradle release tasks intentionally fail when signing material is missing or the referenced keystore cannot be found.

After dependency resolution, analysis, tests, and device verification succeed, build an Android App Bundle with:

```
flutter build appbundle --release
```

The release artifact is written under `build/app/outputs/bundle/release/`. A successful build alone does not verify Play Console declarations, signing ownership, or content licenses. See [GOOGLE_PLAY_RELEASE_CHECKLIST.md](GOOGLE_PLAY_RELEASE_CHECKLIST.md) before submission.

## Project reports

- [Project audit](PROJECT_AUDIT.md)
- [Implemented improvements](IMPROVEMENTS.md)
- [Development report](DEVELOPMENT_REPORT.md)
- [Design system status and tokens](DESIGN_SYSTEM.md)
- [Backup and restore guide](BACKUP_RESTORE_GUIDE.md)
- [Test report](TEST_REPORT.md)
- [Google Play release checklist](GOOGLE_PLAY_RELEASE_CHECKLIST.md)
- [Release checklist summary](RELEASE_CHECKLIST.md)
- [Known issues](KNOWN_ISSUES.md)
- [Database inventory](DATABASE_INVENTORY.md)
- [Application resource map](APP_RESOURCE_MAP.md)

## How to contribute

- **Fork the repository and clone it locally**. Connect your local to the original “upstream” repository by adding it as a remote. Pull in changes from “upstream” often so that you stay up to date so that when you submit your pull request, merge conflicts will be less likely. (See more detailed instructions here.)
- **Create a branch** for your edits.
- **Reference any relevant issues** or supporting documentation in your PR (for example, “Closes #37.”)
- **Include screenshots of the before and after** if your changes include differences in HTML/CSS. Drag and drop the images into the body of your pull request.
- **Test your changes!** Run your changes against any existing tests if they exist and create new ones when needed. Whether tests exist or not, make sure your changes don’t break the existing project.
- **Contribute in the style of the project** to the best of your abilities. This may mean using indents, semi-colons or comments differently than you would in your own repository, but makes it easier for the maintainer to merge, others to understand and maintain in the future.

## Built With

- [Android Studio](https://developer.android.com/studio/install) - How to install Android Studio
- [Flutter](https://flutter.dev) - Flutter Official website

## Author 😊

#### Muhammad Talha Sultan

> You can also follow my GitHub Profile to stay updated about my latest projects: 
> 
> ![GitHub Follow](https://img.shields.io/github/followers/muhammadtalhasultan)

> If you liked the repo then kindly support it by giving it a star ⭐!

## License

MIT License

Copyright (c) 2023 Muhammad Talha Sultan

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
