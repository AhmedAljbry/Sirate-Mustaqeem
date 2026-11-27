import 'package:equatable/equatable.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Category.dart';

class AzkarCategory extends Equatable {
  final int id;
  final int sectionId;
  final String nameWithDiacritics;
  final String nameWithoutDiacritics;
  final int azkarIndex;
  final FavoriteCategory favoriteCategory;

  const AzkarCategory({
    required this.id,
    required this.sectionId,
    required this.nameWithDiacritics,
    required this.nameWithoutDiacritics,
    required this.azkarIndex,
    required this.favoriteCategory,
  });

  @override
  List<Object?> get props => [
    id,
    sectionId,
    nameWithDiacritics,
    nameWithoutDiacritics,
    azkarIndex,
    favoriteCategory,
  ];
}