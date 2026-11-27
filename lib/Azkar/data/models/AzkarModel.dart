import 'package:islamic/Azkar/data/models/FavoriteTasbhiModel.dart';
import 'package:islamic/Azkar/domain/entities/AzkarItem.dart';

class AzkarModel extends Azkar {
  const AzkarModel({
    required super.id,
    required super.category,
    required super.textWithDiacritics,
    required super.textWithoutDiacritics,
    required super.azkarIndex,
    required super.sand,
    required super.counter,
    required super.favoriteTasbhi,
  });

  factory AzkarModel.fromJson(Map<String, dynamic> json) {
    return AzkarModel(
      id: json['id'] ?? 0,
      category: json['category'] ?? 0,
      textWithDiacritics: json['textWithDiacritics'] ?? '',
      textWithoutDiacritics: json['textWithoutDiacritics'] ?? '',
      azkarIndex: json['azkarIndex'] ?? 0,
      sand: json['sand'] ?? '',
      counter: json['counter'] ?? 0,
      favoriteTasbhi: FavoriteTasbhiModel.fromJson(json['favoriteTasbhi'] ?? {}).toEntity(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'textWithDiacritics': textWithDiacritics,
      'textWithoutDiacritics': textWithoutDiacritics,
      'azkarIndex': azkarIndex,
      'sand': sand,
      'counter': counter,
      'favoriteTasbhi': FavoriteTasbhiModel.fromEntity(favoriteTasbhi).toJson(),
    };
  }

  factory AzkarModel.fromEntity(Azkar entity) {
    return AzkarModel(
      id: entity.id,
      category: entity.category,
      textWithDiacritics: entity.textWithDiacritics,
      textWithoutDiacritics: entity.textWithoutDiacritics,
      azkarIndex: entity.azkarIndex,
      sand: entity.sand,
      counter: entity.counter,
      favoriteTasbhi: entity.favoriteTasbhi,
    );
  }

  Azkar toEntity() {
    return Azkar(
      id: id,
      category: category,
      textWithDiacritics: textWithDiacritics,
      textWithoutDiacritics: textWithoutDiacritics,
      azkarIndex: azkarIndex,
      sand: sand,
      counter: counter,
      favoriteTasbhi: favoriteTasbhi,
    );
  }
}
