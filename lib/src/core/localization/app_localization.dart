import 'package:material_ui/material_ui.dart';

const Map<String, String> _arabicText = {
  'My Worship': 'عباداتي',
  'Services': 'الخدمات',
  'Islamic Tools': 'أدوات إسلامية',
  'Islamic Knowledge': 'المعرفة الإسلامية',
  'Saved and search': 'البحث والمحفوظات',
  'All': 'الكل',
  'Favorites': 'المفضلة',
  'No services found': 'لم يتم العثور على خدمات',
  'Clear': 'مسح',
  'Add to favorites': 'إضافة إلى المفضلة',
  'Continue activities': 'متابعة العبادات',
  'Customize home': 'تخصيص الرئيسية',
  'Restore defaults': 'استعادة الافتراضي',
  'Quick services': 'خدمات سريعة',
  'Could not save home layout.': 'تعذّر حفظ ترتيب الصفحة الرئيسية.',
  'Continue your Quran reading and Wird': 'تابع قراءة القرآن والورد اليومي',
  'View and update your prayer records': 'عرض سجل الصلاة وتحديثه',
  'Continue your saved counter': 'متابعة العداد المحفوظ',
  'Open daily remembrance and track completion':
      'افتح الأذكار اليومية وسجّل إنجازك',
  'Review your locally saved fasting days':
      'راجع أيام الصيام المحفوظة على جهازك',
  'Worship dashboard': 'لوحة العبادات',
  'Your worship at a glance': 'ملخص عباداتك',
  'Worship': 'العبادات',
  'Quran and reading': 'القرآن والقراءة',
  'Knowledge and tools': 'المعرفة والأدوات',
  'Find a service': 'ابحث عن خدمة',
  'Search and bookmarks': 'البحث والمحفوظات',
  'Open Quran search': 'البحث في القرآن',
  'Open saved bookmarks': 'المحفوظات',
  'Resume your worship from here.': 'تابع عباداتك من هنا.',
  'Prayer times': 'مواقيت الصلاة',
  'More services': 'خدمات أخرى',
  'Settings': 'الإعدادات',
  'General': 'عام',
  'User Preferences': 'تفضيلات المستخدم',
  'Language and appearance': 'اللغة والمظهر',
  'Notifications and reminders': 'الإشعارات والتذكيرات',
  'Use location for prayer times and Qibla':
      'استخدام الموقع لمواقيت الصلاة والقبلة',
  'Location access is enabled. You can turn it off in Android app settings.':
      'إذن الموقع مفعّل. يمكنك إيقافه من إعدادات تطبيق أندرويد.',
  'Allow location to calculate local prayer times and Qibla direction.':
      'اسمح باستخدام الموقع لحساب مواقيت الصلاة المحلية وتحديد اتجاه القبلة.',
  'Prayer and dhikr alerts are scheduled by Android and can arrive while the app is closed or removed from recent apps. Android force stop, disabled notifications, or strict battery settings can stop or delay them.':
      'يجدول أندرويد تنبيهات الصلاة والذكر ويمكن أن تصل والتطبيق مغلق أو بعد إزالته من التطبيقات الأخيرة. قد يؤدي الإيقاف الإجباري أو تعطيل الإشعارات أو قيود البطارية إلى إيقافها أو تأخيرها.',
  'Backup & Restore': 'النسخ الاحتياطي والاستعادة',
  'Create a private local backup or restore saved data.':
      'أنشئ نسخة احتياطية خاصة على جهازك أو استعد بياناتك المحفوظة.',
  'Local backup privacy description':
      'أنشئ نسخة احتياطية محلية من بياناتك الشخصية المحفوظة على هذا الجهاز، ثم استعدها أو ادمجها عند الحاجة.',
  'Create backup': 'إنشاء نسخة احتياطية',
  'Restore from backup': 'الاستعادة من نسخة احتياطية',
  'Restore last safety backup': 'استعادة آخر نسخة أمان',
  'No valid safety backup was found.': 'لم يتم العثور على نسخة أمان صالحة.',
  'Backup coverage note':
      'تشمل النسخة سجلات الصلاة وأهدافها، وعلامات القرآن وموضع القراءة، وخطة الختمة، والتسبيحات المحفوظة وعدّاد التقدم وسجل الجلسات، وسجلات إتمام الأذكار اليومية، وسجل الصيام الذي أدخله المستخدم، وحسابات الزكاة المحفوظة، وتفضيلات تذكير التسبيح والصلاة على النبي، ومفضلات الأدعية والأحاديث، وتفضيلات القراءة. لا تشمل بيانات الموقع أو أذونات النظام أو مفاتيح الخدمات.',
  'User data is not ready yet.': 'بيانات المستخدم غير جاهزة بعد.',
  'Save user backup': 'حفظ النسخة الاحتياطية',
  'Backup export cancelled.': 'تم إلغاء تصدير النسخة الاحتياطية.',
  'Backup saved successfully.': 'تم حفظ النسخة الاحتياطية بنجاح.',
  'Could not create the backup.': 'تعذّر إنشاء النسخة الاحتياطية.',
  'Restore preview': 'معاينة الاستعادة',
  'Prayer records': 'سجلات الصلاة',
  'Prayer goals': 'أهداف الصلاة',
  'Quran bookmarks': 'علامات القرآن',
  'Saved Quran reading progress': 'موضع القراءة المحفوظ',
  'Active Khatmah plans': 'خطط الختمة النشطة',
  'Saved Tasbih items': 'التسبيحات المحفوظة',
  'Saved Tasbih progress': 'عدادات التسبيح المحفوظة',
  'Tasbih sessions': 'سجل جلسات التسبيح',
  'Tasbih history': 'سجل التسبيح',
  'Tasbih history could not be loaded.': 'تعذّر تحميل سجل التسبيح.',
  'No Tasbih sessions recorded yet.': 'لا توجد جلسات تسبيح مسجلة بعد.',
  'Recent sessions': 'الجلسات الأخيرة',
  'Sessions': 'الجلسات',
  'Repetitions': 'عدد التسبيحات',
  'Completed sessions': 'الجلسات المكتملة',
  'Target completed': 'اكتمل العدد',
  'Partial session': 'جلسة غير مكتملة',
  'Reset session': 'جلسة أعيد عدادها',
  'Interrupted session': 'جلسة انقطعت',
  'In progress': 'قيد التقدم',
  'Azkar completion records': 'سجلات إتمام الأذكار',
  'Fasting records': 'سجلات الصيام',
  'Salawat reminders': 'تذكيرات الصلاة على النبي ﷺ',
  'Enabled': 'مفعّلة',
  'Disabled': 'غير مفعّلة',
  'Fasting Tracker': 'سجل الصيام',
  'Zakat Calculator': 'حاسبة الزكاة',
  'Zakat calculation is an estimate. Nisab, jewelry, investments, and deductible debts can differ by scholarly method. Enter the prices and method you follow.':
      'حساب الزكاة تقديري. قد يختلف النصاب وحكم الحلي والاستثمارات والديون باختلاف الاجتهاد. أدخل الأسعار والطريقة التي تتبعها.',
  'Currency code': 'رمز العملة',
  'Gold price per gram (24k)': 'سعر غرام الذهب عيار 24',
  'Silver price per gram': 'سعر غرام الفضة',
  'Nisab method': 'طريقة حساب النصاب',
  'Gold (85 g, 21k)': 'الذهب (85 غرامًا، عيار 21)',
  'Gold (85 g, 24k)': 'الذهب (85 غرامًا، عيار 24)',
  'Silver (595 g)': 'الفضة (595 غرامًا)',
  'Silver (600 g)': 'الفضة (600 غرام)',
  'Cash': 'النقد',
  'Savings': 'المدخرات',
  'Gold weight (grams)': 'وزن الذهب (غرام)',
  'Gold purity': 'عيار الذهب',
  'Silver weight (grams)': 'وزن الفضة (غرام)',
  'Trade inventory': 'عروض التجارة',
  'Collectible receivables': 'الديون المرجو تحصيلها',
  'Zakatable investment portion': 'الجزء الزكوي من الاستثمارات',
  'Deductible current liabilities': 'الالتزامات الحالية التي تريد خصمها',
  'A lunar year (hawl) has passed': 'اكتمل الحول الهجري',
  'Calculate zakat': 'احسب الزكاة',
  'Gross eligible assets': 'إجمالي الأصول المدخلة',
  'Nisab threshold': 'قيمة النصاب',
  'Net zakatable assets': 'صافي المال بعد الخصم',
  'Zakat due': 'الزكاة المستحقة',
  'Zakat is not due under these inputs.': 'لا تجب الزكاة وفق البيانات المدخلة.',
  'Zakat is due under these inputs.': 'تجب الزكاة وفق البيانات المدخلة.',
  'Calculation history': 'سجل الحسابات',
  'Could not load calculation history.': 'تعذّر تحميل سجل الحسابات.',
  'Market prices and method': 'أسعار السوق وطريقة الحساب',
  'Assets and liabilities': 'الأصول والالتزامات',
  'No saved calculations yet.': 'لا توجد حسابات محفوظة بعد.',
  'Save calculation': 'حفظ الحساب',
  'Calculation saved.': 'تم حفظ الحساب.',
  'Could not save calculation.': 'تعذّر حفظ الحساب.',
  'Delete calculation?': 'حذف هذا الحساب؟',
  'This local record will be deleted.': 'سيُحذف هذا السجل من الجهاز.',
  'Calculation deleted.': 'تم حذف الحساب.',
  'Could not delete calculation.': 'تعذّر حذف الحساب.',
  'Enter valid non-negative amounts and a three-letter currency code.':
      'أدخل مبالغ صحيحة غير سالبة ورمز عملة من ثلاثة أحرف.',
  'Zakat calculations': 'حسابات الزكاة',
  'Fasting information is a personal record. Unmarked days are not considered missed.':
      'هذا سجل شخصي للصيام؛ الأيام غير المسجلة لا تُعد فائتة.',
  'Recorded days this month': 'أيام الصيام المسجلة هذا الشهر',
  'Recorded days this year': 'أيام الصيام المسجلة هذا العام',
  'Previous month': 'الشهر السابق',
  'Next month': 'الشهر التالي',
  'No fasting record for this day.': 'لا يوجد سجل صيام لهذا اليوم.',
  'Fasting completed': 'صمت هذا اليوم',
  'Fast type': 'نوع الصيام',
  'Ramadan': 'رمضان',
  'Make-up': 'قضاء',
  'Voluntary': 'تطوع',
  'Vowed': 'نذر',
  'Other': 'غير ذلك',
  'Optional note': 'ملاحظة اختيارية',
  'Record fast': 'تسجيل الصيام',
  'Update record': 'تحديث السجل',
  'Delete record': 'حذف السجل',
  'Fasting record saved.': 'تم حفظ سجل الصيام.',
  'Could not save fasting record.': 'تعذّر حفظ سجل الصيام.',
  'Fasting record deleted.': 'تم حذف سجل الصيام.',
  'Could not delete fasting record.': 'تعذّر حذف سجل الصيام.',
  'Fasting records could not be loaded.': 'تعذّر تحميل سجلات الصيام.',
  'Daily Azkar progress': 'إنجاز أذكار اليوم',
  'Mark as completed': 'وضع علامة تم',
  'Completed today': 'تم اليوم',
  'Azkars completed today': 'الأذكار المكتملة اليوم',
  'Azkar progress could not be loaded.': 'تعذّر تحميل إنجاز الأذكار.',
  'Could not save Azkar progress.': 'تعذّر حفظ إنجاز الأذكار.',
  'Favorite duas': 'الأدعية المفضلة',
  'Saved reading settings': 'إعدادات القراءة المحفوظة',
  'Restore preview privacy note':
      'اختر الدمج للاحتفاظ بالبيانات الحالية وإضافة ما ينقص، أو الاستبدال لاستبدال البيانات الشخصية المشمولة فقط. تُنشأ لقطة أمان قبل الاستعادة.',
  'Backup created': 'تاريخ النسخة',
  'Merge data': 'دمج البيانات',
  'Replace personal data': 'استبدال البيانات الشخصية',
  'Confirm restore': 'تأكيد الاستعادة',
  'Confirm merge restore details':
      'ستُضاف البيانات الموجودة في النسخة إلى بياناتك الحالية دون حذف سجلاتك الحالية.',
  'Confirm replace restore details':
      'سيتم استبدال البيانات الشخصية التي تشملها النسخة. ستُنشأ لقطة أمان تلقائية قبل المتابعة.',
  'Restore now': 'استعد الآن',
  'Backup restored successfully.': 'تمت استعادة النسخة الاحتياطية بنجاح.',
  'Backup integrity check failed.': 'فشل التحقق من سلامة النسخة الاحتياطية.',
  'This backup file is invalid or unsupported.':
      'ملف النسخة الاحتياطية غير صالح أو غير مدعوم.',
  'Could not restore the backup.': 'تعذّرت استعادة النسخة الاحتياطية.',
  'Restore not started because a safety copy could not be created.':
      'لم تبدأ الاستعادة لتعذّر إنشاء نسخة أمان أولًا.',
  'Backup restored. Restart the app to refresh the saved data.':
      'تمت الاستعادة. أعد تشغيل التطبيق لتحديث البيانات المحفوظة.',
  'Restore failed and previous data was restored.':
      'فشلت الاستعادة وأُعيدت البيانات إلى حالتها السابقة.',
  'Restore and automatic rollback both failed.':
      'فشلت الاستعادة والتراجع التلقائي. لا تحذف بيانات التطبيق واحتفظ بنسختك الحالية.',
  'Restart the app to apply restored settings.':
      'أعد تشغيل التطبيق لتطبيق الإعدادات المستعادة.',
  'Theme': 'المظهر',
  'System': 'حسب النظام',
  'Light': 'فاتح',
  'Dark': 'داكن',
  'Time Format': 'تنسيق الوقت',
  'Notification': 'الإشعارات',
  'Reading position saved.': 'تم حفظ موضع القراءة.',
  'Prayer notifications remain managed by the existing app settings.':
      'تُدار إشعارات الصلاة من إعدادات التطبيق الرئيسية.',
  'Salawat and Tasbih reminders': 'تذكيرات التسبيح والصلاة على النبي ﷺ',
  'Remind me to remember Allah and send blessings upon the Prophet ﷺ.':
      'ذكّرني بذكر الله والصلاة والسلام على النبي ﷺ.',
  'Repeat reminder': 'تكرار التذكير',
  'Every 1 hour': 'كل ساعة',
  'Every 2 hours': 'كل ساعتين',
  'Every 3 hours': 'كل 3 ساعات',
  'Every 4 hours': 'كل 4 ساعات',
  'Every 6 hours': 'كل 6 ساعات',
  'Reminders run from 8:00 AM to 8:00 PM. The interval is a personal reminder setting, not a prescribed religious time.':
      'تصل التذكيرات من 8 صباحًا إلى 8 مساءً. فترة التذكير اختيار شخصي وليست توقيتًا تعبديًا محددًا.',
  'Allow Adhan during Do Not Disturb': 'السماح بتنبيه الأذان أثناء عدم الإزعاج',
  'Android has granted this app access to the Do Not Disturb policy.':
      'تم منح التطبيق إذن الوصول إلى إعداد «عدم الإزعاج» في أندرويد.',
  'This requires Android Do Not Disturb access and the alarm volume to be audible.':
      'يتطلب ذلك إذن «عدم الإزعاج» في أندرويد وأن يكون مستوى صوت المنبّه مسموعًا.',
  'Android may still silence this in Total silence mode or when alarm volume is muted. The app never changes your phone volume.':
      'قد يظل أندرويد يكتم التنبيه في وضع «الصمت التام» أو عند كتم صوت المنبّه. لا يغيّر التطبيق مستوى صوت هاتفك.',
  'Adhan alert sound': 'صوت تنبيه الأذان',
  'Uses the phone alarm sound level. To allow it during Do Not Disturb, grant access in Android settings. The app cannot raise the phone volume.':
      'يستخدم مستوى صوت المنبّه في الهاتف. للسماح به أثناء «عدم الإزعاج»، امنح الإذن من إعدادات أندرويد. لا يستطيع التطبيق رفع مستوى صوت الهاتف.',
  'Uses the phone alarm sound level. Android may still silence it in Total silence mode or when alarm volume is muted. The app cannot raise your phone volume. To allow it through supported Do Not Disturb modes, grant Android access below.':
      'يستخدم مستوى صوت المنبّه في الهاتف. قد يظل أندرويد يكتمه في وضع «الصمت التام» أو عند كتم صوت المنبّه. لا يستطيع التطبيق رفع مستوى صوت هاتفك. للسماح به في أوضاع «عدم الإزعاج» المدعومة، امنح إذن أندرويد أدناه.',
  'Could not save reminder settings.': 'تعذّر حفظ إعدادات التذكير.',
  'Home': 'الرئيسية',
  'Bookmark': 'المحفوظات',
  'Setting': 'الإعدادات',
  'Language': 'اللغة',
  'English': 'الإنجليزية',
  'Arabic': 'العربية',
  'Connect': 'تواصل معنا',
  'Flutter Developer': 'مطور Flutter',
  'Graphic Designer': 'مصمم جرافيك',
  'Quran settings': 'إعدادات القرآن',
  'Customize Quran font, translation mode and styling.':
      'خصّص خط القرآن والترجمة وطريقة العرض.',
  'Prayer time settings': 'إعدادات مواقيت الصلاة',
  'Configure calculation method, school and Hijri adjustment.':
      'اختر طريقة حساب الصلاة والمذهب وتعديل التاريخ الهجري.',
  'Thank you': 'شكرًا لكم',
  'Thank You!': 'شكرًا لكم!',
  'These generous contributors helped make this app a reality!':
      'ساهم هؤلاء الكرام في إنجاز هذا التطبيق.',
  'These generous Sirate Mustaqeem contributors helped to make this app a reality!':
      'ساهم هؤلاء الكرام في إنجاز تطبيق صراط المستقيم.',
  'Rate on App Store': 'قيّم التطبيق',
  'Rate on Google Play': 'قيّم التطبيق على Google Play',
  "Enjoy using 'Sirate Mustaqeem'? Please leave a review to help other Muslims.":
      'هل أعجبك تطبيق صراط المستقيم؟ اترك تقييمًا ليستفيد منه المسلمون.',
  'Share with a friend': 'شارك التطبيق مع صديق',
  'Tell others about the app with a link.':
      'عرّف الآخرين على التطبيق عبر الرابط.',
  'Support this project': 'ادعم المشروع',
  "Support 'Dev Technologies' project to benifit other Muslims.":
      'ادعم مشروع Dev Technologies ليستفيد منه المسلمون.',
  'Configure your experience': 'خصّص تجربتك في التطبيق',
  'You have denied the notification permission previously. Please go to app setting to enabled it.':
      'سبق أن رفضت إذن الإشعارات. انتقل إلى إعدادات التطبيق لتفعيله.',
  'To app setting': 'فتح إعدادات التطبيق',
  'Open app settings': 'فتح إعدادات التطبيق',
  'Open location settings': 'فتح إعدادات الموقع',
  'Coming Soon': 'قريبًا',
  'Hadees': 'حديث',
  'Hadiths': 'الأحاديث',
  'Books': 'الكتب',
  'Sections': 'الأقسام',
  'Section': 'القسم',
  'Page': 'الصفحة',
  'Favorite Hadiths': 'الأحاديث المفضلة',
  'No favorite Hadiths yet.': 'لم تحفظ أي حديث في المفضلة بعد.',
  'Save to favorites': 'أضف إلى المفضلة',
  'Remove from favorites': 'أزل من المفضلة',
  'Added to favorites.': 'أُضيف الحديث إلى المفضلة.',
  'Removed from favorites.': 'أُزيل الحديث من المفضلة.',
  'No more sections.': 'لا توجد أقسام أخرى.',
  'Hadith number': 'رقم الحديث',
  'Go': 'اذهب',
  'Previous': 'السابق',
  'Next': 'التالي',
  'Hadith data: fawazahmed0/hadith-api':
      'مصدر الأحاديث: fawazahmed0/hadith-api',
  'Hadith is unavailable right now.': 'الحديث غير متاح الآن.',
  'Browse Hadiths': 'تصفح الأحاديث',
  'Hadiths could not be loaded.': 'تعذّر تحميل الأحاديث.',
  'No Hadiths found for this number range.':
      'لم يتم العثور على أحاديث في هذا النطاق.',
  'Enter a valid Hadith number.': 'أدخل رقم حديث صحيحًا.',
  'Azkars': 'الأذكار',
  'Others': 'أخرى',
  'Actions:': 'الإجراءات:',
  'Add New Tasbih': 'إضافة تسبيحة جديدة',
  'Edit Tasbih': 'تعديل التسبيحة',
  'Edit': 'تعديل',
  'Copy': 'نسخ',
  'Delete': 'حذف',
  'Input tasbih name here': 'أدخل اسم التسبيحة',
  'Tashbih name cannot be empty': 'لا يمكن ترك اسم التسبيحة فارغًا',
  'Tasbih counts:': 'عدد التسبيحات:',
  'Input tasbih counts here': 'أدخل عدد التسبيحات',
  'Tashbih counter cannot be empty': 'لا يمكن ترك عدد التسبيحات فارغًا',
  'counts': 'العدد',
  '99 Allah Names': 'أسماء الله الحسنى',
  'Allah Names': 'أسماء الله الحسنى',
  '99 Names of Allah': 'أسماء الله الحسنى',
  'Prayer Times': 'مواقيت الصلاة',
  'Qabah Direction': 'اتجاه القبلة',
  'Qiblah Direction': 'اتجاه القبلة',
  'Qiblah direction is': 'اتجاه القبلة',
  'Live TV': 'البث المباشر',
  'Azkars (Hisnul Muslim)': 'الأذكار (حصن المسلم)',
  'Dua': 'الأدعية',
  'Tasbih': 'التسبيح',
  'Al-Quran': 'القرآن الكريم',
  'Quran': 'القرآن',
  'Uthmani Quran': 'القرآن العثماني',
  'Uthmani Mushaf': 'المصحف العثماني',
  'Reading actions': 'إجراءات القراءة',
  'Listen to the Holy Quran': 'استمع إلى القرآن الكريم',
  'Choose a reciter and Surah to start listening.':
      'اختر قارئًا وسورة لبدء الاستماع.',
  'Stop audio': 'إيقاف التلاوة',
  'Search Quran': 'البحث في القرآن',
  'Daily Quran Wird': 'الورد اليومي للقرآن',
  'Worship today': 'عبادتي اليوم',
  'On this device': 'على هذا الجهاز',
  'Today’s portion is complete': 'أتممت ورد اليوم',
  'Current Wird': 'الورد الحالي',
  'Continue reading': 'تابع قراءة الورد',
  'Mark today complete': 'أتممت القراءة',
  'Daily portion progress': 'تقدم ورد اليوم',
  'Current Khatmah': 'الختمة الحالية',
  'New Khatmah': 'ختمة جديدة',
  'Choose the place or Juz where you want to begin the Khatmah.':
      'الرجاء تحديد المكان أو الجزء الذي تريد أن تبدأ منه الختمة',
  'Beginning of the Mushaf': 'بداية المصحف',
  'Start from:': 'البدء من:',
  'Choose how long you want to take to finish, or how much you want to read each day.':
      'الرجاء تحديد المدة التي تريد أن تختم فيها أو كمية الورد اليومي الذي تود قراءته',
  'Khatmah duration:': 'مدة الختمة:',
  'Daily wird amount:': 'كمية الورد:',
  'Continue': 'الاستمرار',
  'Could not load the starting juz.': 'تعذّر تحميل الجزء الذي اخترته.',
  'Previous awrad': 'الأوراد السابقة',
  'Upcoming awrad': 'الأوراد القادمة',
  'Daily portion': 'الورد اليومي',
  'Pages': 'صفحات',
  'Quran index': 'الفهرس',
  'Index': 'الفهرس',
  'Quran reading with audio': 'قراءة مع الصوت',
  'Reading with audio': 'قراءة مع الصوت',
  'Quran audio': 'صوت القرآن',
  'Save position': 'حفظ الموضع',
  'Save page for later': 'حفظ الصفحة للعودة إليها لاحقًا',
  'Remove page bookmark': 'إزالة علامة الصفحة',
  'Page saved for later.': 'تم حفظ الصفحة للعودة إليها لاحقًا.',
  'Page bookmark removed.': 'تمت إزالة علامة الصفحة.',
  'Mark ayah': 'علامة مرجعية',
  'Share': 'مشاركة',
  'Wird beginning bookmarked.': 'تم حفظ بداية الورد في العلامات.',
  'Unable to save bookmark.': 'تعذّر حفظ العلامة.',
  'Ayah bookmarked.': 'تم حفظ الآية في العلامات.',
  'Bookmark removed.': 'تمت إزالة العلامة.',
  'Ayat': 'الآيات',
  'Search Quran ayahs': 'البحث في آيات القرآن',
  'Enter at least two characters to search the Quran text.':
      'اكتب حرفين على الأقل للبحث في نص القرآن.',
  'Quran search unavailable': 'تعذّر البحث في القرآن',
  'Check your internet connection and try again.':
      'تحقق من اتصال الإنترنت وحاول مرة أخرى.',
  'Open this ayah': 'افتح هذه الآية',
  'Search Surah, Juz, or ayah text…': 'ابحث عن سورة أو جزء أو نص آية…',
  'Set up a daily reading plan': 'أنشئ خطة قراءة يومية',
  'Choose how many Quran pages to read each day. Your plan is saved on this device.':
      'اختر عدد صفحات القرآن التي تريد قراءتها يوميًا. تُحفظ خطتك على هذا الجهاز.',
  'Pages per day': 'صفحات يوميًا',
  'Start plan': 'ابدأ الخطة',
  'Update plan': 'تحديث الخطة',
  'Edit pages per day': 'تعديل عدد الصفحات اليومية',
  'Start reading': 'ابدأ القراءة',
  'Read Quran': 'اقرأ القرآن',
  "Mark today's wird complete": 'أتممت ورد اليوم',
  'Completed pages': 'الصفحات المكتملة',
  'Estimated days remaining': 'الأيام المتبقية تقريبًا',
  'Completed reading days': 'أيام القراءة المكتملة',
  'Your Quran completion plan is complete.': 'أتممت خطة قراءة القرآن.',
  'Start a new Khatmah': 'ابدأ ختمة جديدة',
  'Reset plan': 'إعادة ضبط الخطة',
  'Reset your current Quran reading progress?':
      'هل تريد إعادة ضبط تقدمك الحالي في قراءة القرآن؟',
  'Cancel': 'إلغاء',
  'Save': 'حفظ',
  'Enter a number from 1 to 604.': 'أدخل عددًا من 1 إلى 604.',
  'Listen to this page': 'استمع إلى هذه الصفحة',
  'Listen to this ayah': 'استمع إلى هذه الآية',
  'Play full Surah': 'تشغيل السورة كاملة',
  'Play full Juz': 'تشغيل الجزء كاملًا',
  'Use offline Quran': 'استخدم نسخة القرآن دون اتصال',
  'Bookmark ayah': 'أضف الآية إلى المفضلة',
  'Remove bookmark': 'إزالة الآية من المفضلة',
  'Unable to load Quran text from AlQuran Cloud.':
      'تعذّر تحميل نص القرآن من AlQuran Cloud.',
  'Could not load audio for this selection.': 'تعذّر تحميل صوت هذا الاختيار.',
  'Could not load reciters. Using the saved list.':
      'تعذّر تحميل القرّاء. تُستخدم القائمة المحفوظة.',
  'Unable to load this Quran page.': 'تعذّر تحميل صفحة القرآن.',
  'Could not load audio for this page.': 'تعذّر تحميل صوت هذه الصفحة.',
  'Search Surahs': 'البحث عن سورة',
  'Search Juz': 'البحث عن جزء',
  'Search': 'بحث',
  'Surah': 'السورة',
  'Juz': 'الجزء',
  'No results': 'لا توجد نتائج',
  'Search by name, number, place…': 'ابحث بالاسم أو الرقم أو مكان النزول…',
  'Type a Surah name (English/Arabic) or number.':
      'اكتب اسم السورة بالعربية أو الإنجليزية أو رقمها.',
  'Type a Juz name or number (e.g. “2”).': 'اكتب اسم الجزء أو رقمه (مثل «2»).',
  'Could not open this verse in the Quran.': 'تعذّر فتح هذه الآية في القرآن.',
  'Quran Styling Option': 'خيارات تنسيق القرآن',
  'Verse by verse': 'آيةً آية',
  'Audio reciter': 'قارئ القرآن',
  'Show translation': 'إظهار الترجمة',
  'Translation mode': 'لغة الترجمة',
  'Quran font size': 'حجم خط القرآن',
  'Quran font family': 'نوع خط القرآن',
  'Translation font size': 'حجم خط الترجمة',
  'Translation font family': 'نوع خط الترجمة',
  'Quran type': 'نوع عرض القرآن',
  'QCF scroll direction': 'اتجاه تمرير صفحات المصحف',
  'English (Saheeh)': 'الإنجليزية (صحيح)',
  'English (Clear Quran)': 'الإنجليزية (القرآن الواضح)',
  'Turkish (Saheeh)': 'التركية (صحيح)',
  'Malayalam (Abdul Hameed)': 'المالايالامية (عبد الحميد)',
  'Persian (Hussein Dari)': 'الفارسية (حسين دري)',
  'French (Hamidullah)': 'الفرنسية (حميد الله)',
  'Italian (Piccardo)': 'الإيطالية (بيكاردو)',
  'Dutch (Siregar)': 'الهولندية (سيريجار)',
  'Portuguese': 'البرتغالية',
  'Russian (Kuliev)': 'الروسية (كولييف)',
  'Urdu': 'الأردية',
  'Bengali': 'البنغالية',
  'Indonesian': 'الإندونيسية',
  'Chinese': 'الصينية',
  'Spanish': 'الإسبانية',
  'Swedish': 'السويدية',
  'Kurdish (Sorani)': 'الكردية (السورانية)',
  'Kurdish (Badini)': 'الكردية (البادينية)',
  'Persian': 'الفارسية',
  'Russian': 'الروسية',
  'Prayer Timing': 'مواقيت الصلاة',
  'Salah Tracker': 'متابعة الصلاة',
  'Saved Tasbih counter': 'عداد التسبيح المحفوظ',
  'Saved counter': 'العدد المحفوظ',
  'Tasbih progress could not be loaded.': 'تعذّر تحميل تقدم التسبيح.',
  'Salah settings': 'إعدادات متابعة الصلاة',
  'Today': 'اليوم',
  'Calendar': 'التقويم',
  'Statistics': 'الإحصاءات',
  'Motivation': 'التشجيع',
  'Today’s prayer progress': 'تقدم الصلوات اليوم',
  'Completed': 'المكتملة',
  'On time': 'في وقتها',
  'Late': 'متأخرة',
  'Missed': 'الفائتة',
  'Not applicable': 'غير منطبقة',
  'Not recorded': 'غير مسجلة',
  'Next prayer': 'الصلاة القادمة',
  'Prayer times are not available.': 'مواقيت الصلاة غير متاحة.',
  'Record prayer': 'سجّل الصلاة',
  'Edit record': 'تعديل التسجيل',
  'Prayed on time': 'صُلّيت في وقتها',
  'Prayed late': 'صُلّيت متأخرة',
  'Clear record': 'مسح التسجيل',
  'Only you decide what to record. Unrecorded prayers stay unrecorded.':
      'أنت من يحدد ما تسجّله. الصلوات غير المسجلة تبقى غير مسجلة.',
  'Prayer records could not be loaded.': 'تعذّر تحميل سجل الصلاة.',
  'Retry': 'إعادة المحاولة',
  'Prayer records for': 'سجل الصلاة ليوم',
  'Sun short': 'أحد',
  'Mon short': 'إثن',
  'Tue short': 'ثلا',
  'Wed short': 'أرب',
  'Thu short': 'خمي',
  'Fri short': 'جمع',
  'Sat short': 'سبت',
  'Complete': 'مكتمل',
  'Partially recorded': 'مسجل جزئيًا',
  'Missed prayer recorded': 'سُجلت صلاة فائتة',
  'No records': 'لا توجد تسجيلات',
  'No applicable prayers': 'لا توجد صلوات واجبة التطبيق',
  'Complete days': 'أيام مكتملة',
  'Days with a missed prayer recorded': 'أيام سُجلت فيها صلاة فائتة',
  'No applicable prayers in this period.':
      'لا توجد صلوات واجبة التطبيق في هذه الفترة.',
  'No prayer records in this period.': 'لا توجد تسجيلات صلاة في هذه الفترة.',
  'This week': 'هذا الأسبوع',
  'This month': 'هذا الشهر',
  'This year': 'هذه السنة',
  'Prayers completed': 'الصلوات المكتملة',
  'Consistency among recorded prayers': 'الانتظام في الصلوات المسجلة',
  'Unknown records are excluded from completion and missed counts.':
      'لا تُحتسب الصلوات غير المسجلة ضمن المكتملة أو الفائتة.',
  'By prayer': 'حسب الصلاة',
  'Weekly personal goal': 'هدفك الأسبوعي',
  'Complete five prayers on a day': 'إتمام الصلوات الخمس في اليوم',
  'days': 'أيام',
  'Personal consistency': 'الانتظام الشخصي',
  'Current streak': 'الاستمرار الحالي',
  'Longest streak': 'أطول فترة انتظام',
  'Days with no applicable prayers do not add to or break a streak.':
      'الأيام التي لا تنطبق فيها صلوات لا تزيد الاستمرارية ولا تقطعها.',
  'Achievements': 'الإنجازات',
  'First recorded prayer': 'تسجيل أول صلاة',
  'One complete day': 'يوم مكتمل',
  'Three days consistent': 'ثلاثة أيام من الانتظام',
  'Seven days consistent': 'سبعة أيام من الانتظام',
  'Thirty days consistent': 'ثلاثون يومًا من الانتظام',
  'Fajr recorded on time': 'تسجيل الفجر في وقته',
  'A verse about prayer': 'آية عن الصلاة',
  'Al-Baqarah 2:238': 'سورة البقرة، الآية ٢٣٨',
  'An authentic hadith about prayer': 'حديث صحيح عن الصلاة',
  'The five daily prayers and one Friday prayer to the next are an expiation for what occurs between them, provided major sins are avoided.':
      'الصلوات الخمس والجمعة إلى الجمعة مكفّرات لما بينهن ما لم تُغشَ الكبائر.',
  'Sahih Muslim 233a • Book of Purification': 'صحيح مسلم ٢٣٣أ • كتاب الطهارة',
  'The verse and hadith are shown with their sources.':
      'عُرضت الآية والحديث مع ذكر مصدريهما.',
  'Enable prayer tracking': 'تفعيل متابعة الصلاة',
  'Prayer tracking is turned off.': 'متابعة الصلاة متوقفة.',
  'Keep your prayer records private on this device.':
      'احتفظ بسجل صلاتك محليًا على هذا الجهاز.',
  'Motivation messages': 'رسائل التشجيع',
  'Show gentle reminders based on your chosen records.':
      'اعرض رسائل تشجيع لطيفة بناءً على تسجيلاتك.',
  'Focus prayer': 'الصلاة المستهدفة',
  'Target days this week': 'عدد الأيام المستهدفة هذا الأسبوع',
  'All prayers': 'كل الصلوات',
  'Prayer time notifications': 'إشعارات مواقيت الصلاة',
  'Prayer alarms and 30-minute follow-ups are managed by the main notification setting.':
      'تدير إعدادات الإشعارات تنبيهات الصلاة والتذكير بعدها بثلاثين دقيقة.',
  'Prayer data is stored locally. Cloud synchronization is not enabled.':
      'يُحفظ سجل الصلاة على الجهاز فقط، والمزامنة السحابية غير مفعّلة.',
  'Export prayer history': 'تصدير سجل الصلاة',
  'Share a JSON backup that you choose where to send.':
      'شارك نسخة احتياطية بصيغة JSON واختر وجهة إرسالها.',
  'Delete prayer history': 'حذف سجل الصلاة',
  'Delete prayer history?': 'هل تريد حذف سجل الصلاة؟',
  'Delete all prayer records, goals, and tracking settings from this device?':
      'هل تريد حذف سجلات الصلاة والأهداف وإعدادات المتابعة من هذا الجهاز؟',
  'Prayer tracking data deleted.': 'تم حذف بيانات متابعة الصلاة.',
  'Prayer tracker is preparing.': 'يجري تجهيز متابعة الصلاة.',
  'Complete prayer days': 'أيام إتمام الصلاة',
  'Prayer motivation start': 'ابدأ بخطوة يسيرة؛ سجّل صلاتك كما كانت.',
  'Prayer motivation small steps': 'كل صلاة تحافظ عليها خطوة ثابتة.',
  'Prayer motivation continue': 'أحسنت، واصل المحافظة على صلاتك.',
  'Prayer motivation complete': 'ما شاء الله، أتممت الصلوات الخمس اليوم.',
  'Calculation method': 'طريقة الحساب',
  'Asr school': 'مذهب صلاة العصر',
  'Prayer day offset': 'تعديل يوم الصلاة',
  'Hijri date adjustment': 'تعديل التاريخ الهجري',
  'Reset to defaults': 'استعادة الإعدادات الافتراضية',
  'Fajr': 'الفجر',
  'Fazr': 'الفجر',
  'Sunrise': 'الشروق',
  'Dhuhr': 'الظهر',
  'Asr': 'العصر',
  'Maghrib': 'المغرب',
  'Isha': 'العشاء',
  'Madina': 'مدنية',
  'Makki': 'مكية',
  'Muslim World League': 'رابطة العالم الإسلامي',
  'Umm al-Qura (Makkah)': 'أم القرى (مكة المكرمة)',
  'Allow your location': 'السماح بالوصول إلى موقعك',
  'Your location is used to calculate prayer times and point the Qibla. When prayer times are refreshed online, your coordinates are sent to the Aladhan prayer-times service.':
      'يُستخدم موقعك لحساب مواقيت الصلاة واتجاه القبلة. وعند تحديث المواقيت عبر الإنترنت، تُرسل إحداثياتك إلى خدمة الأذان.',
  'Location': 'الموقع',
  'Prayer times use your saved location. To change it, update location permission and accuracy in your device settings.':
      'تُحسب مواقيت الصلاة حسب موقعك المحفوظ. لتغييره، حدّث إذن الموقع ودقته من إعدادات الجهاز.',
  'Location unavailable': 'الموقع غير متاح',
  'OK': 'حسنًا',
  'Allow your notification': 'السماح بالإشعارات',
  'Notifications are used for prayer reminders. You can change this choice later in Settings.':
      'تُستخدم الإشعارات للتذكير بالصلاة. يمكنك تغيير هذا الخيار لاحقًا من الإعدادات.',
  'Android may ask for access to schedule exact prayer reminders so they arrive on time.':
      'قد يطلب أندرويد إذن جدولة تنبيهات الصلاة بدقة لتصل في وقتها.',
  'Sure, I like that': 'نعم، أوافق',
  'Not now': 'ليس الآن',
  'Quran Ayat of the Day': 'آية اليوم',
  'Hadees of the Day': 'حديث اليوم',
  'Image of the Day': 'صورة اليوم',
  'Loading Image of the Day': 'جارٍ تحميل صورة اليوم',
  'Unable to load image at this time. \$error': 'تعذّر تحميل الصورة الآن.',
  'Continue Reading Surah \$lastSurahName': 'متابعة قراءة سورة \$lastSurahName',
  'Continue Reading \$lastJuzName': 'متابعة قراءة \$lastJuzName',
  'Collection': 'المجموعات',
  'Aya: \${dua.ayaNumber}': 'الآية: \${dua.ayaNumber}',
  'You have not favorited or bookmarked any Qurans, Tasbihs or Duas.':
      'لم تحفظ أي آيات أو تسبيحات أو أدعية في المفضلة بعد.',
  'No chapters found.': 'لم يتم العثور على أبواب.',
  'No Azkars found.': 'لم يتم العثور على أذكار.',
  'No Azkar categories available.': 'لا توجد فئات للأذكار.',
  'Unable to load Azkars right now.': 'تعذّر تحميل الأذكار الآن.',
  'Unable to load Azkar chapters right now.': 'تعذّر تحميل أبواب الأذكار الآن.',
  'Something went wrong.': 'حدث خطأ ما.',
  'No internet connection.': 'لا يوجد اتصال بالإنترنت.',
  'No internet connection. Please try again.':
      'لا يوجد اتصال بالإنترنت. حاول مرة أخرى.',
  'No internet connection available. Please pconnect to the internet.':
      'لا يوجد اتصال بالإنترنت. تحقق من اتصالك وحاول مجددًا.',
  'Unable to load Live TV channels.': 'تعذّر تحميل قنوات البث المباشر.',
  'Unable to play this channel right now.': 'تعذّر تشغيل هذه القناة الآن.',
  'Unable to play audio right now.': 'تعذّر تشغيل الصوت الآن.',
  'Unable to play surah audio right now.': 'تعذّر تشغيل تلاوة السورة الآن.',
  'Watch': 'مشاهدة',
  'Live': 'مباشر',
  'Paused': 'متوقف مؤقتًا',
  'Full screen': 'ملء الشاشة',
  'Exit full screen': 'الخروج من ملء الشاشة',
  'Unfortunately, compass for kiblah direction cannot be displayed as this phone does not have the magnetometer sensor.':
      'يتعذّر عرض اتجاه القبلة لأن هاتفك لا يحتوي على مستشعر البوصلة.',
  'Qiblah direction is ': 'اتجاه القبلة ',
  'North': 'الشمال',
  'North-East': 'الشمال الشرقي',
  'East': 'الشرق',
  'South-East': 'الجنوب الشرقي',
  'South': 'الجنوب',
  'South-West': 'الجنوب الغربي',
  'West': 'الغرب',
  'North-West': 'الشمال الغربي',
  'Route not found': 'لم يتم العثور على الصفحة',
  'Location is not enabled.': 'خدمة الموقع غير مفعّلة.',
  'Location is not enabled. Please go to setting to enable it.':
      'خدمة الموقع غير مفعّلة. انتقل إلى الإعدادات لتفعيلها.',
  'Unable to read your location. Check your device settings and try again.':
      'تعذّرت قراءة موقعك. تحقق من إعدادات الجهاز وحاول مجددًا.',
  'Location permission was not granted.': 'لم يتم منح إذن الموقع.',
  'Read database failed. Try again later.':
      'تعذّرت قراءة قاعدة البيانات. حاول لاحقًا.',
  'Connection closed while receiving data':
      'انقطع الاتصال أثناء استقبال البيانات.',
  'Connection interupted. Please reconnect to the internet.':
      'انقطع الاتصال. تحقق من اتصالك بالإنترنت.',
  'Notification service initialization failed': 'تعذّر تهيئة خدمة الإشعارات.',
  'The device time zone is unavailable.': 'المنطقة الزمنية للجهاز غير متاحة.',
  'A Muslim is a brother of another Muslim, so he should not oppress him, nor should he hand him over to an oppressor. Whoever has fulfilled the needs of his brother, Allah will fulfil his needs; whoever has brought his (Muslim) brother out of a discomfort, Allah will bring him out of the discomforts of the Day of Resurrection, and whoever has screened a Muslim, Allah will screen him(of his faults) on the Day of Resurrection.':
      'المسلم أخو المسلم، لا يظلمه ولا يسلمه. ومن كان في حاجة أخيه كان الله في حاجته، ومن فرّج عن مسلم كربة فرّج الله عنه كربة من كرب يوم القيامة، ومن ستر مسلمًا ستره الله يوم القيامة.',
  '- Prophet Muhammad (PBUH)': '— النبي محمد ﷺ',
  'Bukhari, Mazalim (Injustices), 3': 'صحيح البخاري، كتاب المظالم، رقم 3',
  'The team is working on this feature and it will be available soon. Stay tuned!':
      'نعمل على هذه الميزة وستتوفر قريبًا. ترقّبوا ذلك!',
};

String localizeText(String source, Locale locale) {
  if (locale.languageCode != 'ar') return source;

  final normalized = source.trim();
  if (normalized.length > 2 &&
      normalized.startsWith('"') &&
      normalized.endsWith('"')) {
    return localizeText(normalized.substring(1, normalized.length - 1), locale);
  }
  final exact = _arabicText[normalized];
  if (exact != null) return exact;

  final ayah = RegExp(r'^Aya: (\d+)$').firstMatch(normalized);
  if (ayah != null) return 'الآية: ${ayah.group(1)}';

  final surahAyah = RegExp(r'^Surah (.+) - Ayah (\d+)$').firstMatch(normalized);
  if (surahAyah != null) {
    return 'سورة ${surahAyah.group(1)} - الآية ${surahAyah.group(2)}';
  }

  final continueSurah = RegExp(
    r'^Continue Reading Surah (.+)$',
  ).firstMatch(normalized);
  if (continueSurah != null)
    return 'متابعة قراءة سورة ${continueSurah.group(1)}';

  final continueJuz = RegExp(r'^Continue Reading (.+)$').firstMatch(normalized);
  if (continueJuz != null) return 'متابعة قراءة ${continueJuz.group(1)}';

  final matchedSearch = RegExp(
    r'^Nothing matched [“"](.+)[”"]. Try a different spelling\.$',
  ).firstMatch(normalized);
  if (matchedSearch != null)
    return 'لم يُعثر على «${matchedSearch.group(1)}». جرّب كتابة مختلفة.';

  final matchedJuz = RegExp(
    r'^Nothing matched [“"](.+)[”"]. Try searching by number\.$',
  ).firstMatch(normalized);
  if (matchedJuz != null)
    return 'لم يُعثر على «${matchedJuz.group(1)}». جرّب البحث بالرقم.';

  final imageError = RegExp(
    r'^Unable to load image at this time\.',
  ).hasMatch(normalized);
  if (imageError) return 'تعذّر تحميل الصورة الآن.';

  final playingAyah = RegExp(
    r'^Playing Surah (\d+) • Ayah (\d+)$',
  ).firstMatch(normalized);
  if (playingAyah != null) {
    return 'تشغيل سورة ${playingAyah.group(1)} • الآية ${playingAyah.group(2)}';
  }

  final playSurah = RegExp(r'^Play full Surah (\d+)$').firstMatch(normalized);
  if (playSurah != null) return 'تشغيل السورة كاملة: ${playSurah.group(1)}';

  final audioInfo = RegExp(
    r'^Type: (.+) • Language: (.+) • Quality: (.+) kbps$',
  ).firstMatch(normalized);
  if (audioInfo != null) {
    return 'النوع: ${localizeText(audioInfo.group(1)!, locale)} • اللغة: '
        '${localizeText(audioInfo.group(2)!, locale)} • الجودة: '
        '${audioInfo.group(3)} كيلوبت/ثانية';
  }

  final surahPlace = RegExp(
    r'^(Madina|Makki) - (\d+) ayat$',
  ).firstMatch(normalized);
  if (surahPlace != null) {
    return '${localizeText(surahPlace.group(1)!, locale)} - ${surahPlace.group(2)} آية';
  }

  return source;
}

extension AppLocalizationContext on BuildContext {
  String tr(String source) =>
      localizeText(source, Localizations.localeOf(this));

  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
}
