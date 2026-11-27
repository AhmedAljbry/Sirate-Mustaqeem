import 'package:islamic/Azkar/domain/entities/Sections.dart';

class SectionsModel extends Sections {
  const SectionsModel({
    required super.id,
    required super.name,
    required super.category,
  });

  factory SectionsModel.fromJson(Map<String, dynamic> json) {
    return SectionsModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      category: json['category'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
    };
  }

  factory SectionsModel.fromEntity(Sections entity) {
    return SectionsModel(
      id: entity.id,
      name: entity.name,
      category: entity.category,
    );
  }

  Sections toEntity() {
    return Sections(
      id: id,
      name: name,
      category: category,
    );
  }
}
