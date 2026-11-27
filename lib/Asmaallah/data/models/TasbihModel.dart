import 'package:islamic/Asmaallah/domain/entities/Tasbih.dart'; // غيّر المسار حسب مشروعك

class TasbihModel extends Tasbih {
  TasbihModel({
    required super.id,
    required super.name,
    required super.counter,
  });

  factory TasbihModel.fromJson(Map<String, dynamic> json) {
    return TasbihModel(
      id: json['id'],
      name: json['name'],
      counter: json['counter'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'counter': counter,
    };
  }

  /// تحويل من Model إلى Entity
  Tasbih toEntity() {
    return Tasbih(
      id: id,
      name: name,
      counter: counter,
    );
  }

  /// تحويل من Entity إلى Model
  factory TasbihModel.fromEntity(Tasbih entity) {
    return TasbihModel(
      id: entity.id,
      name: entity.name,
      counter: entity.counter,
    );
  }
}
