
import 'package:islamic/Hadith/domain/entities/Books.dart';

class BookModel extends Book {
  const BookModel({
    required super.id,
    required super.bookName,
    required super.writerName,
    required super.aboutWriter,
    required super.writerDeath,
    required super.bookSlug,
    required super.hadithsCount,
    required super.chaptersCount,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] ?? 0,
      bookName: json['bookName'] ?? '',
      writerName: json['writerName'] ?? '',
      aboutWriter: json['aboutWriter'],
      writerDeath: json['writerDeath'] ?? '',
      bookSlug: json['bookSlug'] ?? '',
      hadithsCount: json['hadithsCount'] ?? 0,
      chaptersCount: json['chaptersCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookName': bookName,
      'writerName': writerName,
      'aboutWriter': aboutWriter,
      'writerDeath': writerDeath,
      'bookSlug': bookSlug,
      'hadithsCount': hadithsCount,
      'chaptersCount': chaptersCount,
    };
  }

  factory BookModel.fromEntity(Book entity) {
    return BookModel(
      id: entity.id,
      bookName: entity.bookName,
      writerName: entity.writerName,
      aboutWriter: entity.aboutWriter,
      writerDeath: entity.writerDeath,
      bookSlug: entity.bookSlug,
      hadithsCount: entity.hadithsCount,
      chaptersCount: entity.chaptersCount,
    );
  }

  Book toEntity() {
    return Book(
      id: id,
      bookName: bookName,
      writerName: writerName,
      aboutWriter: aboutWriter,
      writerDeath: writerDeath,
      bookSlug: bookSlug,
      hadithsCount: hadithsCount,
      chaptersCount: chaptersCount,
    );
  }
}
