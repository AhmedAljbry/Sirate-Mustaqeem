// عدّل المسار حسب مشروعك

import 'package:islamic/quran/domain/entities/Ayahs/Soar.dart';

class SoarModel extends Soar {
   SoarModel({
    required super.id,
    required super.name,
    required super.timing_link,
  });

  factory SoarModel.fromJson(Map<String, dynamic> json) => SoarModel(
    id: json["id"],
    name: json["name"],
    timing_link: json["timing_link"],
  );
}
