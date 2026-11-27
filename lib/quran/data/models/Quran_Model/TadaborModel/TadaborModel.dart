 // غيّر المسار حسب مشروعك

import 'package:islamic/quran/domain/entities/Tadabor/Tadabor.dart';

class TadaborModel extends Tadabor {
   TadaborModel({
    required super.id,
    required super.sora_name,
    required super.reciter_name,
    required super.video_url,
    required super.image_url,
  });

  factory TadaborModel.fromJson(Map<String, dynamic> json) => TadaborModel(
    id: json["id"],
    sora_name: json["sora_name"],
    reciter_name: json["reciter_name"],
    video_url: json["video_url"],
    image_url: json["image_url"],
  );
}
