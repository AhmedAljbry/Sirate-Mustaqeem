 // غير المسار حسب مشروعك

import 'package:islamic/quran/domain/entities/Ayahs/Read.dart';

class ReadModel extends Read {
   ReadModel({
    required super.id,
    required super.soar_count,
    required super.name,
    required super.rewaya,
    required super.folder_url,
    required super.soar_link,
  });

  factory ReadModel.fromJson(Map<String, dynamic> json) => ReadModel(
    id: json["id"],
    soar_count: json["soar_count"],
    name: json["name"],
    rewaya: json["rewaya"],
    folder_url: json["folder_url"],
    soar_link: json["soar_link"],
  );
}
