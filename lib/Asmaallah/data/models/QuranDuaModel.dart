
import 'package:islamic/Asmaallah/domain/entities/QuranDua.dart';

class QuranDuaModel extends QuranDua {
  QuranDuaModel({
    required super.id,
    required super.surah,
    required super.ayaNum,
    required super.aya,
  });

  factory QuranDuaModel.fromJson(Map<String, dynamic> json) {
    return QuranDuaModel(
      id: json['id'],
      surah: json['surah'],
      ayaNum: json['ayaNum'],
      aya: json['aya'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'surah': surah,
      'ayaNum': ayaNum,
      'aya': aya,
    };
  }

  QuranDua toEntity() {
    return QuranDua(
      id: id,
      surah: surah,
      ayaNum: ayaNum,
      aya: aya,
    );
  }
}
