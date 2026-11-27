import 'package:islamic/quran/domain/entities/Riwaya.dart'; // غير المسار حسب مشروعك

class RiwayaModel extends Riwaya {
  RiwayaModel({
    required super.id,
    required super.name,
  });

  factory RiwayaModel.fromJson(Map<String, dynamic> json) => RiwayaModel(
    id: json["id"],
    name: json["name"],
  );
}
