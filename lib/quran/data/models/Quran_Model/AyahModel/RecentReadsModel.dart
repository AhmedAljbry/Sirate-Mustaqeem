// عدل المسار حسب مشروعك

import 'package:islamic/quran/domain/entities/Ayahs/Recent_Reads.dart';

class LetterModel extends Letter {
   LetterModel({
    required super.id,
    required super.name,
    required super.server,
    required super.surah_total,
    required super.moshaf_type,
    required super.surah_list,
  });

  factory LetterModel.fromJson(Map<String, dynamic> json) => LetterModel(
    id: json["id"],
    name: json["name"],
    server: json["server"],
    surah_total: json["surah_total"],
    moshaf_type: json["moshaf_type"],
    surah_list: json["surah_list"],
  );
}

class RecentReadsModel extends RecentReads {
   RecentReadsModel({
    required super.id,
    required super.name,
    required super.letter,
    required List<Letter> super.moshaf,
  });

  factory RecentReadsModel.fromJson(Map<String, dynamic> json) =>
      RecentReadsModel(
        id: json["id"],
        name: json["name"],
        letter: json["letter"],
        moshaf: List<LetterModel>.from(
          json["moshaf"].map((e) => LetterModel.fromJson(e)),
        ),
      );
}
