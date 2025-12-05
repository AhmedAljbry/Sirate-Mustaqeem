import 'package:islamic/quran/domain/entities/Live/TV.dart';

class TvModel extends Tv {
   TvModel({
    required super.id,
    required super.name,
    required super.url,
  });

  factory TvModel.fromJson(Map<String, dynamic> json) => TvModel(
    id: json["id"],
    name: json["name"],
    url: json["url"],
  );
}
