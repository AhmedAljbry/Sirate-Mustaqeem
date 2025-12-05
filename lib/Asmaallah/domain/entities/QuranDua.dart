import 'package:equatable/equatable.dart';

class QuranDua extends Equatable {
  final int id;
  final String surah;
  final int ayaNum;
  final String aya;

  const QuranDua({
    required this.id,
    required this.surah,
    required this.ayaNum,
    required this.aya,
  });

  @override
  List<Object?> get props => [id, surah, ayaNum, aya];
}
