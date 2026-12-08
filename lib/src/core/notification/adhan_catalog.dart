class AdhanVoiceOption {
  const AdhanVoiceOption({
    required this.id,
    required this.titleKey,
    required this.subtitleKey,
    required this.androidRawSound,
    required this.assetPath,
    this.previewUrl,
  });

  final String id;
  final String titleKey;
  final String subtitleKey;
  final String androidRawSound;
  final String assetPath;
  final String? previewUrl;
}

class AdhanCatalog {
  AdhanCatalog._();

  static const String defaultVoiceId = 'levantine';

  static const List<AdhanVoiceOption> voices = [
    AdhanVoiceOption(
      id: 'makkah',
      titleKey: 'Makkah Al-Mukarramah Adhan',
      subtitleKey: 'Grand Mosque Adhan (bundled offline)',
      androidRawSound: 'adhan',
      assetPath: 'assets/sound/adhan.ogg',
    ),
    AdhanVoiceOption(
      id: 'madinah',
      titleKey: 'Madinah Al-Munawwarah Adhan',
      subtitleKey: 'Prophet’s Mosque style',
      androidRawSound: 'adhan',
      assetPath: 'assets/sound/adhan.ogg',
      previewUrl: 'https://www.islamcan.com/audio/adhan/azan2.mp3',
    ),
    AdhanVoiceOption(
      id: 'alaqsa',
      titleKey: 'Al-Aqsa Mosque Adhan',
      subtitleKey: 'Jerusalem style',
      androidRawSound: 'adhan',
      assetPath: 'assets/sound/adhan.ogg',
      previewUrl: 'https://www.islamcan.com/audio/adhan/azan3.mp3',
    ),
    AdhanVoiceOption(
      id: 'afasy',
      titleKey: 'Mishary Al-Afasy Adhan',
      subtitleKey: 'Melodic recitation style',
      androidRawSound: 'adhan',
      assetPath: 'assets/sound/adhan.ogg',
      previewUrl: 'https://www.islamcan.com/audio/adhan/azan1.mp3',
    ),
    AdhanVoiceOption(
      id: 'abdulbasit',
      titleKey: 'Abdulbasit Abdulsamad Adhan',
      subtitleKey: 'Classic Egyptian recitation style',
      androidRawSound: 'adhan',
      assetPath: 'assets/sound/adhan.ogg',
      previewUrl: 'https://www.islamcan.com/audio/adhan/azan4.mp3',
    ),
    AdhanVoiceOption(
      id: 'qatami',
      titleKey: 'Nasser Al-Qatami Adhan',
      subtitleKey: 'Reverent Haramain style',
      androidRawSound: 'adhan',
      assetPath: 'assets/sound/adhan.ogg',
      previewUrl: 'https://www.islamcan.com/audio/adhan/azan5.mp3',
    ),
    AdhanVoiceOption(
      id: 'fajr_makkah',
      titleKey: 'Fajr Adhan (Makkah)',
      subtitleKey: 'Dawn Adhan with As-Salatu Khayrun Minan-Nawm',
      androidRawSound: 'adhan',
      assetPath: 'assets/sound/adhan.ogg',
      previewUrl: 'https://www.islamcan.com/audio/adhan/azan6.mp3',
    ),
    AdhanVoiceOption(
      id: 'ali_mulla',
      titleKey: 'Sheikh Ali Ahmed Mulla Adhan',
      subtitleKey: 'Classic Grand Mosque Makkah style',
      androidRawSound: 'adhan',
      assetPath: 'assets/sound/adhan.ogg',
      previewUrl: 'https://www.islamcan.com/audio/adhan/azan7.mp3',
    ),
    AdhanVoiceOption(
      id: 'husary',
      titleKey: 'Mahmoud Khalil Al-Husary Adhan',
      subtitleKey: 'Measured classic Egyptian style',
      androidRawSound: 'adhan',
      assetPath: 'assets/sound/adhan.ogg',
      previewUrl: 'https://www.islamcan.com/audio/adhan/azan8.mp3',
    ),
    AdhanVoiceOption(
      id: 'rifat',
      titleKey: 'Sheikh Muhammad Rifat Adhan',
      subtitleKey: 'Historic Cairo radio style',
      androidRawSound: 'adhan',
      assetPath: 'assets/sound/adhan.ogg',
      previewUrl: 'https://www.islamcan.com/audio/adhan/azan9.mp3',
    ),
    AdhanVoiceOption(
      id: 'dosari',
      titleKey: 'Yasser Al-Dosari Adhan',
      subtitleKey: 'Haramain emotional style',
      androidRawSound: 'adhan',
      assetPath: 'assets/sound/adhan.ogg',
      previewUrl: 'https://www.islamcan.com/audio/adhan/azan10.mp3',
    ),
    AdhanVoiceOption(
      id: 'hijazi',
      titleKey: 'Hijazi Haramain Adhan',
      subtitleKey: 'Traditional Hijazi maqam style',
      androidRawSound: 'adhan',
      assetPath: 'assets/sound/adhan.ogg',
      previewUrl: 'https://www.islamcan.com/audio/adhan/azan11.mp3',
    ),
    AdhanVoiceOption(
      id: 'levantine',
      titleKey: 'Levantine Mosque Adhan',
      subtitleKey: 'Traditional Damascus style',
      androidRawSound: 'adhan',
      assetPath: 'assets/sound/adhan.ogg',
      previewUrl: 'https://www.islamcan.com/audio/adhan/azan12.mp3',
    ),
    AdhanVoiceOption(
      id: 'takbir',
      titleKey: 'Short Takbir Chime',
      subtitleKey: 'Gentle short alert (bundled offline)',
      androidRawSound: 'slow_spring_board',
      assetPath: 'assets/sound/slow_spring_board.mp3',
    ),
  ];

  static AdhanVoiceOption byId(String? id) {
    return voices.firstWhere(
      (voice) => voice.id == id,
      orElse: () => voices.firstWhere(
        (voice) => voice.id == defaultVoiceId,
        orElse: () => voices.first,
      ),
    );
  }
}
