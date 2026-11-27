import 'package:islamic/Azkar/domain/entities/Favorite_Tasbhi.dart';

class FavoriteTasbhiModel extends FavoriteTasbhi {
  const FavoriteTasbhiModel({
    required super.id,
    required super.itemId,
  });

  factory FavoriteTasbhiModel.fromJson(Map<String, dynamic> json) {
    return FavoriteTasbhiModel(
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

  factory FavoriteTasbhiModel.fromEntity(FavoriteTasbhi entity) {
    return FavoriteTasbhiModel(
      id: entity.id,
      itemId: entity.itemId,
    );
  }

  FavoriteTasbhi toEntity() {
    return FavoriteTasbhi(
      id: id,
      itemId: itemId,
    );
  }
}
