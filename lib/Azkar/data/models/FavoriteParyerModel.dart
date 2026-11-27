import 'package:islamic/Azkar/domain/entities/Favorite_Prayer.dart';

class FavoritePrayerModel extends FavoritePrayer {
  const FavoritePrayerModel({
    required super.id,
    required super.itemId,
  });

  factory FavoritePrayerModel.fromJson(Map<String, dynamic> json) {
    return FavoritePrayerModel(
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

  factory FavoritePrayerModel.fromEntity(FavoritePrayer entity) {
    return FavoritePrayerModel(
      id: entity.id,
      itemId: entity.itemId,
    );
  }

  FavoritePrayer toEntity() {
    return FavoritePrayer(
      id: id,
      itemId: itemId,
    );
  }
}
