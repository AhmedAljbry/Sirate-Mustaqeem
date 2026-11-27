import 'package:islamic/Azkar/data/models/FavoriteParyerModel.dart';

import 'package:islamic/Azkar/domain/entities/Prayer.dart';

class PrayerModel extends Prayer {
  const PrayerModel({
    required super.id,
    required super.surah,
    required super.ayaNum,
    required super.aya,
    required super.favorite,
  });

  factory PrayerModel.fromJson(Map<String, dynamic> json) {
    return PrayerModel(
      id: json['id'] ?? 0,
      surah: json['surah'] ?? '',
      ayaNum: json['ayaNum'] ?? 0,
      aya: json['aya'] ?? '',
      favorite: FavoritePrayerModel.fromJson(json['favorite'] ?? {}).toEntity(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'surah': surah,
      'ayaNum': ayaNum,
      'aya': aya,
      'favorite': FavoritePrayerModel.fromEntity(favorite).toJson(),
    };
  }

  factory PrayerModel.fromEntity(Prayer entity) {
    return PrayerModel(
      id: entity.id,
      surah: entity.surah,
      ayaNum: entity.ayaNum,
      aya: entity.aya,
      favorite: entity.favorite,
    );
  }

  Prayer toEntity() {
    return Prayer(
      id: id,
      surah: surah,
      ayaNum: ayaNum,
      aya: aya,
      favorite: favorite,
    );
  }
}
