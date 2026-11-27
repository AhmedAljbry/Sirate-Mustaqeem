import 'package:equatable/equatable.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Tasbhi.dart';

class Azkar extends Equatable {
  final int id;
  final int category;
  final String textWithDiacritics;
  final String textWithoutDiacritics;
  final int azkarIndex;
  final String sand;
  final int counter;
  final FavoriteTasbhi favoriteTasbhi;

  const Azkar({
    required this.id,
    required this.category,
    required this.textWithDiacritics,
    required this.textWithoutDiacritics,
    required this.azkarIndex,
    required this.sand,
    required this.counter,
    required this.favoriteTasbhi
  });


  @override
  List<Object?> get props => [
    id,
    category,
    textWithDiacritics,
    textWithoutDiacritics,
    azkarIndex,
    sand,
    counter,
    favoriteTasbhi
  ];
}
