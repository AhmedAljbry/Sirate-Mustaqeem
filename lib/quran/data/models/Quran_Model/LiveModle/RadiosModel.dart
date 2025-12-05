// غيّر المسار حسب مشروعك

import 'package:islamic/quran/domain/entities/Live/radios.dart';

class RadiosModel extends Radios {
   RadiosModel({
    required super.id,
    required super.name,
    required super.url,
    required super.recent_date,
  });

  factory RadiosModel.fromJson(Map<String, dynamic> json) => RadiosModel(
    id: json["id"],
    name: json["name"],
    url: json["url"],
    recent_date: json["recent_date"],
  );
}
