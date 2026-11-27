import 'package:islamic/Azkar/data/models/FavoriteCategoryModel.dart';
import 'package:islamic/Azkar/domain/entities/AzkarCategory.dart';

class AzkarCategoryModel extends AzkarCategory {
  const AzkarCategoryModel({
    required super.id,
    required super.sectionId,
    required super.nameWithDiacritics,
    required super.nameWithoutDiacritics,
    required super.azkarIndex,
    required super.favoriteCategory,
  });

  factory AzkarCategoryModel.fromJson(Map<String, dynamic> json) {
    return AzkarCategoryModel(
      id: json['id'] ?? 0,
      sectionId: json['sectionId'] ?? 0,
      nameWithDiacritics: json['nameWithDiacritics'] ?? '',
      nameWithoutDiacritics: json['nameWithoutDiacritics'] ?? '',
      azkarIndex: json['azkarIndex'] ?? 0,
      favoriteCategory: FavoriteCategoryModel.fromJson(json['favorite'] ?? {}).toEntity(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sectionId': sectionId,
      'nameWithDiacritics': nameWithDiacritics,
      'nameWithoutDiacritics': nameWithoutDiacritics,
      'azkarIndex': azkarIndex,
      'favorite': FavoriteCategoryModel.fromEntity(favoriteCategory).toJson(),
    };
  }

  factory AzkarCategoryModel.fromEntity(AzkarCategory entity) {
    return AzkarCategoryModel(
      id: entity.id,
      sectionId: entity.sectionId,
      nameWithDiacritics: entity.nameWithDiacritics,
      nameWithoutDiacritics: entity.nameWithoutDiacritics,
      azkarIndex: entity.azkarIndex,
      favoriteCategory: entity.favoriteCategory,
    );
  }

  AzkarCategory toEntity() {
    return AzkarCategory(
      id: id,
      sectionId: sectionId,
      nameWithDiacritics: nameWithDiacritics,
      nameWithoutDiacritics: nameWithoutDiacritics,
      azkarIndex: azkarIndex,
      favoriteCategory: favoriteCategory,
    );
  }
}