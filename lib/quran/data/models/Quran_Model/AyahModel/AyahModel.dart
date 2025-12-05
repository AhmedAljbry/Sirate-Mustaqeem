// غير المسار حسب مشروعك

import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';

class AyahModel extends Ayah {
   AyahModel({
    required super.ayahid,
    required super.polygon,
    required super.start_time,
    required super.end_time,
    required super.page,
  });

  factory AyahModel.fromJson(Map<String, dynamic> json) => AyahModel(
    ayahid: json["ayahid"],
    polygon: json["polygon"],
    start_time: json["start_time"],
    end_time: json["end_time"],
    page: json["page"],
  );
}
