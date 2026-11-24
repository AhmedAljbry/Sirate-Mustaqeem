# مخطط موارد التطبيق

هذا المخطط مبني على ملفات المشروع وتعريفات `pubspec.yaml` ومراجع الموارد في الكود.

## خريطة الاعتماد

```mermaid
flowchart TD
    APP[تطبيق Sirate Mustaqeem]

    APP --> FLUTTER[موارد Flutter المحلية]
    FLUTTER --> DB[assets/latest.db<br/>أدعية، أجزاء، أذكار]
    FLUTTER --> IMG[assets/images<br/>أيقونات ورسوم وصور]
    FLUTTER --> FONT[assets/fonts<br/>خطوط القرآن والعربية]
    FLUTTER --> SOUND[assets/sound<br/>ملف صوت إشعار MP3]

    APP --> DATA[مصادر بيانات ومحتوى]
    DATA --> QURAN[حزمة quran<br/>نص القرآن وبياناته]
    DATA --> AZKAR[حزمة muslim_data_flutter<br/>الأذكار وأبوابها]
    DATA --> LOCAL[SQLite على الجهاز<br/>مفضلة القرآن وتغييرات المستخدم]

    APP --> ONLINE[خدمات الإنترنت]
    ONLINE --> PRAYER[Aladhan API<br/>مواقيت الصلاة]
    ONLINE --> TV[mp3quran.net<br/>قائمة قنوات التلفاز المباشر]
    ONLINE --> AUDIO[islamic.network<br/>صوت تلاوات القرآن]
    APP --> PLATFORM[موارد المنصات]
    PLATFORM --> ANDROID[Android: أيقونات، شاشة بدء، نغمة إشعار]
    PLATFORM --> IOS[iOS: أيقونات، شاشة بدء، نغمة إشعار]
```

## موارد Flutter المحلية

| المسار أو المجموعة | العدد | المحتوى والاستخدام |
|---|---:|---|
| `assets/latest.db` | 1 | قاعدة البيانات الأولية: 68 دعاءً، 30 جزءًا، و13 ذكرًا. |
| `assets/images/` | 95 | 70 SVG للأيقونات والرسومات، 13 ملف JSON لحركات Lottie، و12 صورة PNG/JPG. |
| `assets/fonts/` | 4 | خط `Uthman` بوزنين، وخطا `Jameel` و`arsura`. |
| `assets/sound/` | 1 | `slow_spring_board.mp3`. المجلد معلن في `pubspec.yaml`، ولم أجد استدعاءً مباشرًا لهذا الملف من Dart. |
| جذر `assets/` | 2 صورة إضافية | `banner.png` و`logo.png`؛ مستخدمتان في README فقط، وغير مدرجتين في قائمة أصول Flutter داخل `pubspec.yaml`. |

### مجموعات الصور والرسوم

- `images/core/svg/`: شعار التطبيق ورسمة شاشة البدء.
- `images/core/json/`: التحميل، تنزيل المحتوى، اكتمال الإجراء، وحالة المحفوظات الفارغة.
- `images/navigation_icon/svg/`: أيقونات التبويبات والتنقل.
- `images/home_icon/`: رموز الصلاة والوقت والموقع، ورسوم متحركة.
- `images/collection_icon/svg/`: رموز القرآن والأذكار والتسبيح والمجموعات.
- `images/qiblat_icon/svg/`: رسومات البوصلة والقبلة.
- `images/praying_time/svg/`: رموز أوقات الصلاة.
- `images/setting_icon/svg/`: أيقونات الإعدادات والتواصل والمظهر والإشعارات.
- `images/error/lottie_json/` و`images/permission/lottie_json/`: رسوم حالات الخطأ والأذونات.
- `images/tasbih_icon/svg/` و`images/dua_icon/svg/` و`images/quran_icon/svg/`: أدوات التسبيح والدعاء والقرآن.
- `images/image_of_the_day/`: ست صور. بطاقة «صورة اليوم» في `random_image_card.dart` معلّقة حاليًا، لذلك الصور موجودة في الحزمة لكن لا تظهر من هذه البطاقة الآن.

## قاعدة البيانات المحلية

- الملف المضمّن `assets/latest.db` هو بذرة بيانات التثبيت الأول.
- ينسخ التطبيق قاعدة البيانات إلى مساحة التطبيق باسم `siratemustaqeem-db.db`.
- ينشأ جدول `quran_favourites` داخل نسخة الجهاز عند التشغيل.
- ينشئ التطبيق جداول محلية لسجل الصلاة والتسبيح والأذكار والصيام وحسابات الزكاة عند التشغيل.
- المفضلة وتغييرات التسبيح للمستخدم تبقى في نسخة الجهاز؛ تحديث الملف المضمّن وحده لا يغيّر نسخ المستخدمين الحالية.
- لا يوجد ملف قاعدة بيانات آخر في المشروع بحسب جرد امتدادات SQLite المعتادة.

## مصادر المحتوى والخدمات

- **القرآن:** النص الأساسي في قارئ السور والأجزاء والورد يأتي من AlQuran Cloud. حزمة Flutter `quran` تبقى لمعلومات الفهرس والترجمات المحلية، وللقارئ الاحتياطي دون اتصال؛ وحزمة `qcf_quran` تعرض خط المصحف عند اختيار QCF.
- **AlQuran Cloud:** يستخدم التطبيق `/surah` و`/juz` و`/page` للنص، و`/edition` لقائمة القرّاء، وبيانات الصوت لتشغيل الآيات والسور والأجزاء والصفحات.
- **الأذكار:** حزمة `muslim_data_flutter` للفئات والأبواب والنصوص.
- **مواقيت الصلاة:** `https://api.aladhan.com/v1/timings/`.
- **التلفاز المباشر:** تُحمّل قائمة القنوات من `https://www.mp3quran.net/api/v3/live-tv`، ثم تُفتح روابط البث التي ترجعها الخدمة.
- **صوت القرآن:** تُحمّل ملفات التلاوة من `https://cdn.islamic.network/quran/audio/`.
- **الموقع الجغرافي:** يستخدم التطبيق خدمات الموقع والترميز الجغرافي على الجهاز لحساب الموقع والقبلة.

## موارد Android وiOS

- Android: أيقونات المشغّل في `android/app/src/main/res/mipmap-*`، صورة المشغّل في `drawable/`، شاشة البدء في `launch_background.xml`، ونغمة الإشعار في `res/raw/slow_spring_board.mp3`.
- iOS: أيقونات التطبيق وشاشة البدء داخل `ios/Runner/Assets.xcassets/`، ونغمة الإشعار `ios/slow_spring_board.aiff`.
- خدمة الإشعارات تشير إلى نغمة Android ونسخة iOS كلٌ بصيغته الخاصة.

## نقاط واضحة للمراجعة

1. تحديد ما إذا كان ينبغي نقل `banner.png` و`logo.png` إلى أصول Flutter أو إبقاؤهما للتوثيق فقط.
2. تقرير مصير صور «صورة اليوم»؛ البطاقة التي تعرضها غير مفعّلة حاليًا.
3. التحقق مما إذا كان `assets/sound/slow_spring_board.mp3` مطلوبًا؛ إشعار Android يستخدم نسخة `res/raw` بالفعل.
4. موارد الأيقونات والشاشات الأصلية للمنصات منفصلة عن صور `assets/images` وتُدار من مجلدي Android وiOS.
