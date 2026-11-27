import 'package:equatable/equatable.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Prayer.dart';

class Prayer extends Equatable {
  final int id;
  final String surah;
  final int ayaNum;
  final String aya;
  final FavoritePrayer favorite;

  const Prayer({
    required this.id,
    required this.surah,
    required this.ayaNum,
    required this.aya,
    required this.favorite,
  });



  @override
  List<Object?> get props => [id, surah, ayaNum, aya, favorite];
}
