import 'package:equatable/equatable.dart';

class Book extends Equatable {
  final int id;
  final String bookName;
  final String writerName;
  final String? aboutWriter;
  final String writerDeath;
  final String bookSlug;
  final int hadithsCount;
  final int chaptersCount;

  const Book({
    required this.id,
    required this.bookName,
    required this.writerName,
    required this.aboutWriter,
    required this.writerDeath,
    required this.bookSlug,
    required this.hadithsCount,
    required this.chaptersCount,
  });

  @override
  List<Object?> get props => [
    id,
    bookName,
    writerName,
    aboutWriter,
    writerDeath,
    bookSlug,
    hadithsCount,
    chaptersCount,
  ];
}
