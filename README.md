# 🕌 صراط مستقيم — Sirate Mustaqeem

<p align="center">
  <img src="assets/brand/sirate_logo.png" alt="Sirate Mustaqeem Logo" width="180" />
</p>

<p align="center">
  <b>رفيقك اليومي للعبادة والذكر • Your Daily Companion for Worship & Remembrance</b><br>
  <b>تطبيق إسلامي متكامل مبني بتقنية Flutter للأجهزة الذكية</b><br>
  <b>Comprehensive Islamic Lifestyle, Quran, Prayer Times, Adhkar & Worship App Built with Flutter</b>
</p>

---

## 🌐 اللغات / Languages
- [العربية](#-عربي)
- [English](#-english)

---

<a name="-عربي"></a>
## 🇸🇦 عربي

### 📖 نبذة عن المشروع
**صراط مستقيم (Sirate Mustaqeem)** هو تطبيق إسلامي شامل وعصري مصمم بواجهة أنيقة تدعم اللغتين العربية والإنجليزية والوضعين الفاتح والداكن. يجمع التطبيق بين مواقيت الصلاة الدقيقة، والأذان بأصوات متعددة، والقرآن الكريم مع خطة الختمة الذكية، والأذكار اليومية التفاعلية، والتقويم الهجري المتكامل، والعديد من الأدوات الإسلامية اليومية مع العمل بكفاءة عالية محلياً (Offline-First).

### 🚀 أبرز المميزات المدعومة
- **مواقيت الصلاة والأذان المتقدم:**
  - عدّاد تنازلي مباشر بالثواني (`HH:MM:SS`) للصلاة القادمة مع شريط تقدم وخلفيات ديناميكية تتغير حسب وقت الصلاة.
  - عدّاد تنازلي صامت ومباشر في شريط الإشعارات بالخلفية.
  - **أصوات أذان متعددة** (أذان الحرم المكي، المسجد النبوي، المسجد الأقصى، مشاري العفاسي، عبد الباسط، ناصر القطامي، أذان الفجر، وتنبيه قصير) مع **خانة معاينة الأذان** الصوتية ومعاينة شاشة التنبيه الكاملة.
  - تذكيرات لطيفة بعد الصلاة وتنبيهات الصلاة على النبي ﷺ.
- **القرآن الكريم وخطة الختمة الذكية:**
  - تصفح المصحف الشريف بالسور والأجزاء والصفحات مع التلاوة الصوتية والبحث والمحفوظات.
  - **خطة الختمة:** إمكانية البدء من أي جزء (من الأول إلى الثلاثين) حتى بدون إنترنت، مع حساب مدة الإتمام المتوقعة وتاريخها، وحساب مقدار **التأخر** (بالأيام والصفحات مع خطة التعويض) أو **التقدم** عن الجدول.
- **الأذكار والتسبيح اليومي:**
  - عرض واضح لعدد مرات قراءة كل ذكر (`يُقرأ X مرات`) مع عدّاد تفاعلي، وشريط تقدم، وإتمام تلقائي عند بلوغ العدد المطلوب، وخيار إخفاء الأذكار المكتملة، والقراءة الصوتية للأذكار.
  - مسبحة إلكترونية متكاملة مع حفظ التقدم وسجل الجلسات.
- **التقويم الهجري المتكامل:**
  - تقويم هجري شهري مع التاريخ الميلادي المقابل، وتمييز الأيام البيض والجمعة والمناسبات الإسلامية.
  - محوّل تاريخ دقيق (هجري ⇄ ميلادي) وتعديل الرؤية الشرعية (`-2` إلى `+2` يوم).
- **أدوات ومعرفة إسلامية إضافية:**
  - اتجاه القبلة بالبوصلة، سجل الصلوات، متتبع الصيام، حاسبة الزكاة، أسماء الله الحسنى، الأدعية والأحاديث النبوية، والبث المباشر للحرمين.
- **الأمان والنسخ الاحتياطي والتحديثات:**
  - نسخ احتياطي محلي واستعادة كاملة لبيانات المستخدم، مع دعم التحقق من تحديثات المتجر عبر Google Play In-App Updates.

### 🛠️ البنية التقنية (Tech Stack)
- **Framework:** Flutter (Channel stable, 3.38+)
- **Language:** Dart 3.10+
- **State Management:** BLoC / Cubit (`flutter_bloc`, `hydrated_bloc`)
- **Local Storage:** SQLite (`sqflite`) + `shared_preferences`
- **Audio & Notifications:** `just_audio`, `flutter_local_notifications`, `timezone`
- **Updates:** `in_app_update` (Google Play In-App Updates) & `package_info_plus`

---

<a name="-english"></a>
## 🇬🇧 English

### 📖 Overview
**Sirate Mustaqeem** is a modern, comprehensive Islamic lifestyle & worship application built with Flutter. Supporting both Arabic and English alongside Light & Dark themes, it delivers accurate prayer times with live countdowns, multiple Adhan voices with interactive previews, the Holy Quran with an intelligent Khatmah planner, interactive Adhkar with repetition tracking, a full Hijri calendar & date converter, Qibla compass, and offline-first local persistence.

### 🌟 Key Capabilities & Feature Matrix

| Category | Feature | Description | Implementation Status |
|----------|---------|-------------|:---------------------:|
| **Prayer** | Live Prayer Timings | Second-by-second countdown, progress bar & dynamic period backgrounds | **WORKING** |
| **Prayer** | Background Countdown | Ongoing silent chronometer notification for next prayer | **WORKING** |
| **Prayer** | Multiple Adhans & Preview | 8 Adhan voices, audio preview, full-screen alarm preview & test alert | **WORKING** |
| **Quran** | Quran Reader & Audio | Surah/Juz/Page reader, audio player, search & bookmarks | **WORKING** |
| **Quran** | Smart Khatmah Planner | Start from any Juz (1–30), completion forecast, behind & ahead tracking | **WORKING** |
| **Adhkar** | Interactive Adhkar | Clear target repetition badges, progress bars, auto-complete & TTS | **WORKING** |
| **Adhkar** | Digital Tasbih | Saved counters, session history & daily tracking | **WORKING** |
| **Calendar** | Full Hijri Calendar | Monthly Hijri/Gregorian grid, Islamic events, White Days & converter | **WORKING** |
| **Tools** | Qibla, Fasting & Zakat | Compass Qibla, Salah tracker, Fasting tracker & Zakat calculator | **WORKING** |
| **System** | Backup & In-App Updates | Local backup/restore & Google Play In-App Update integration | **WORKING** |

---

## 📂 Project Architecture / هيكلية المشروع

```text
Sirat-E-Mustaqeem/
├── android/                 # Android native platform, Adhan raw resources & signing config
├── assets/                  # Fonts (Uthman, Jameel), brand artwork, sound & SVG assets
├── lib/
│   ├── routes/              # Named route generator
│   └── src/
│       ├── core/            # Design system, localization, DB service, notifications & updates
│       └── features/        # Feature-driven modules:
│           ├── azkar/       # Daily Adhkar with target counters & TTS
│           ├── hijri_calendar/ # Full Hijri calendar, events & date converter
│           ├── home/        # Home dashboard & live upcoming prayer card
│           ├── prayer_timing/ # Prayer timings, dynamic backgrounds & Adhan alarm
│           ├── qibla/       # Qibla compass
│           ├── quran/       # Quran reader, audio & Smart Khatmah planner
│           ├── salah_tracking/ # Prayer log & tracking
│           ├── setting/     # Preferences, Adhan preview box & update checker
│           ├── splash/      # Cinematic 6-phase animated splash screen
│           ├── tasbih/      # Digital Tasbih & session tracking
│           └── zakat/       # Zakat calculator
├── test/                    # Automated unit & widget test suite (54 tests)
├── pubspec.yaml             # Flutter dependencies declaration
└── README.md                # Documentation & Getting Started guide
```

---

## ⚡ Getting Started & Installation / التثبيت والتشغيل

### Prerequisites / المتطلبات
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (version 3.38 or newer)
- Android SDK (API 36 recommended)
- Java Development Kit (JDK 17)

### Step-by-Step Setup / خطوات الإعداد

1. **Clone the repository / استنساخ المستودع:**
   ```bash
   git clone https://github.com/AhmedAljbry/islamic.git
   cd islamic
   ```

2. **Install Flutter packages / تثبيت الحزم:**
   ```bash
   flutter pub get
   ```

3. **Run static analysis / فحص جودة الكود:**
   ```bash
   flutter analyze --no-pub
   ```

4. **Run test suite / تشغيل الاختبارات:**
   ```bash
   flutter test
   ```
   *(All 54 automated tests pass)*

5. **Run on Device or Emulator / تشغيل التطبيق:**
   ```bash
   flutter run
   ```

6. **Build Release APK / AAB / بناء حزمة الإنتاج:**
   ```bash
   flutter build apk --release
   flutter build appbundle --release
   ```

---

## 🔒 Security & Exclusions Notice / إشعار الأمان والاستثناءات

This repository is curated to maintain clean standards:
- Generated build directories (`build/`, `.dart_tool/`) are strictly excluded.
- Private keystores (`*.jks`, `*.keystore`), `android/key.properties`, and local SDK paths are excluded.
- Sensitive API credentials are not committed.

---

## 📄 License / الترخيص

This project is developed for Islamic community benefit and mobile distribution. Please consult the repository owner for licensing terms and permissions.

---

**تم التطوير من قبل Eng. Ahmed Algabri • Developed by Eng. Ahmed Algabri**
