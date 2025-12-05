import 'package:islamic/Azkar/domain/entities/Favorite_Category.dart';

class FavoriteCategoryModel extends FavoriteCategory {
  const FavoriteCategoryModel({
    required super.id,
    required super.itemId,
  });

  factory FavoriteCategoryModel.fromJson(Map<String, dynamic> json) {
    return FavoriteCategoryModel(
      id: json['id'] ?? 0,
      itemId: json['itemId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itemId': itemId,
    };
  }

  factory FavoriteCategoryModel.fromEntity(FavoriteCategory entity) {
    return FavoriteCategoryModel(
      id: entity.id,
      itemId: entity.itemId,
    );
  }

  FavoriteCategory toEntity() {
    return FavoriteCategory(
      id: id,
      itemId: itemId,
    );
  }
}
