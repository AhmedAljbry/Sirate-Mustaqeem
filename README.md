# Islamic – All-in-One Muslim Companion App  
### Flutter • Multi-Platform (Android / iOS / Web / Desktop)

**Islamic** is an all-in-one Flutter application that brings together the most important daily tools and services a Muslim needs in one clean, modern, and easy-to-use app.

The goal of the app is to provide a single hub for:
- Prayer times
- Quran reading
- Adhkar & Duas
- Qibla direction
- Hijri calendar
- Dhikr counter
- Islamic reminders

---

## 🖼 App Preview

![Islamic App Preview](Gemini_Generated_Image_4e1uv84e1uv84e1u.png)

---

## 🌟 Core Features (Planned / In Development)

> Depending on the current development progress, some of these modules may be partially implemented or planned for future versions.

### 1️⃣ Prayer Times (Salah)
- Location-based prayer times
- Support for different calculation methods
- Highlight current prayer
- Countdown to next prayer
- Optional notifications / reminders

### 2️⃣ Quran Module
- Browse Surahs & Juz
- Ayah view with basic navigation
- Support for bookmarking favorite Ayat (planned)
- Possibility to add Tafsir or translations later

### 3️⃣ Adhkar & Duas
- Morning & Evening Adhkar
- Adhkar after Salah
- General daily Duas
- Favorite / frequently used Adhkar

### 4️⃣ Qibla Direction
- Simple Qibla compass screen
- Uses device sensors & location (planned)
- Clear indication of Kaaba direction

### 5️⃣ Hijri Calendar & Important Dates
- Show today’s Hijri date alongside Gregorian
- Highlight key Islamic dates:
  - Ramadan
  - Eid al-Fitr
  - Eid al-Adha
  - Arafah
- Potential support for events & reminders

### 6️⃣ Tasbih Counter (Dhikr)
- Digital Tasbih with:
  - Count
  - Reset
  - Simple UI for one-hand use

### 7️⃣ General Islamic Tools (Future)
- Zakat helper  
- Fasting tracker  
- Masjid finder  
- Custom reminders for ibadah  

---

## 🧰 Tech Stack

- **Framework:** Flutter (Dart)
- **Platforms:**
  - Android
  - iOS
  - Web
  - Windows / macOS / Linux (via Flutter desktop)
- **State Management:** To be chosen (Provider / Riverpod / BLoC)
- **Backend / Data:** Local JSON / APIs (depending on future integration)
- **UI:**
  - Modern, minimal, focused on readability
  - Dark / Light theme (planned)

---

## 🧱 Project Structure (Suggested)

```text
lib/
  core/
    theme/           # Colors, typography, app theme
    constants/       # Shared constants
    utils/           # Helpers, formatters
    routing/         # App routes
  features/
    home/            # Main dashboard
    prayers/         # Prayer times module
    quran/           # Quran screens
    adhkar/          # Adhkar & Duas
    qibla/           # Qibla compass
    hijri/           # Hijri calendar
    tasbih/          # Dhikr counter
  widgets/           # Shared UI components
  app.dart
  main.dart
