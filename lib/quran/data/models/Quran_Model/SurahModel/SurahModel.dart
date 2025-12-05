// غيّر المسار حسب مكان ملف الكلاسات

import 'package:islamic/quran/domain/entities/suwar/Suwar.dart';

class SurahModel extends Surah {
  const SurahModel({
    required super.id,
    required super.name,
    required super.startPage,
    required super.endPage,
    required super.makkia,
    required super.type,
  });

  factory SurahModel.fromJson(Map<String, dynamic> json) => SurahModel(
    id: json["id"],
    name: json["name"],
    startPage: json["startPage"],
    endPage: json["endPage"],
    makkia: json["makkia"],
    type: json["type"],
  );
}

class SuwarModel extends Suwar {
  const SuwarModel({
    required List<Surah> super.suwar,
  });

  factory SuwarModel.fromJson(Map<String, dynamic> json) => SuwarModel(
    suwar: List<SurahModel>.from(
      json["suwar"].map((e) => SurahModel.fromJson(e)),
    ),
  );
}
