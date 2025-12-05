

import 'package:islamic/quran/domain/entities/Tafsir/tafsir.dart';

class TafsirItemModel extends TafsirItem {
   TafsirItemModel({
    required super.id,
    required super.suraId,
    required super.tafsirId,
    required super.url,
    required super.name,
  });

  factory TafsirItemModel.fromJson(Map<String, dynamic> json) => TafsirItemModel(
    id: json["id"],
    suraId: json["suraId"],
    tafsirId: json["tafsirId"],
    url: json["url"],
    name: json["name"],
  );
}
