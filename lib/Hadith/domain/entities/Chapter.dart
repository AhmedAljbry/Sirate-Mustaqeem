import 'package:equatable/equatable.dart';

class Chapter extends Equatable {
  final int id;
  final String chapterNumber;
  final String chapterArabic;
  final String bookSlug;

  const Chapter({
    required this.id,
    required this.chapterNumber,
    required this.chapterArabic,
    required this.bookSlug,
  });

  @override
  List<Object?> get props => [
    id,
    chapterNumber,
    chapterArabic,
    bookSlug,
  ];
}
