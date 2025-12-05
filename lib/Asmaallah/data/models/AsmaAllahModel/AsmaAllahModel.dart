import 'package:islamic/Asmaallah/domain/entities/Asmaallah.dart';

class AsmaAllahModel extends AsmaAllah {
  AsmaAllahModel({
    required super.id,
    required super.name,
    required super.description,
  });

  factory AsmaAllahModel.fromJson(Map<String, dynamic> json) {
    return AsmaAllahModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }

  /// تحويل من Model إلى Entity
  AsmaAllah toEntity() {
    return AsmaAllah(
      id: id,
      name: name,
      description: description,
    );
  }

  /// تحويل من Entity إلى Model
  factory AsmaAllahModel.fromEntity(AsmaAllah entity) {
    return AsmaAllahModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
    );
  }
}
