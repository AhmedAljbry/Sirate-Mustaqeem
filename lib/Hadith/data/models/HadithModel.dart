import 'package:islamic/Hadith/domain/entities/Hadith.dart';
import 'package:islamic/Hadith/data/models/BookModel.dart';
import 'package:islamic/Hadith/data/models/ChapterModel.dart';

class HadithModel extends Hadith {
  const HadithModel({
    required super.id,
    required super.hadithNumber,
    required super.hadithArabic,
    required super.headingArabic,
    required super.chapterId,
    required super.bookSlug,
    required super.volume,
    required super.status,
    required super.book,
    required super.chapter,
  });

  factory HadithModel.fromJson(Map<String, dynamic> json) {
    return HadithModel(
      id: json['id'] ?? 0,
      hadithNumber: json['hadithNumber'] ?? 0,
      hadithArabic: json['hadithArabic'] ?? '',
      headingArabic: json['headingArabic'] ?? '',
      chapterId: json['chapterId'] ?? 0,
      bookSlug: json['bookSlug'] ?? '',
      volume: json['volume'] ?? '',
      status: json['status'] ?? '',
      book: BookModel.fromJson(json['book'] ?? {}).toEntity(),
      chapter: ChapterModel.fromJson(json['chapter'] ?? {}).toEntity(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hadithNumber': hadithNumber,
      'hadithArabic': hadithArabic,
      'headingArabic': headingArabic,
      'chapterId': chapterId,
      'bookSlug': bookSlug,
      'volume': volume,
      'status': status,
      'book': BookModel.fromEntity(book).toJson(),
      'chapter': ChapterModel.fromEntity(chapter).toJson(),
    };
  }

  factory HadithModel.fromEntity(Hadith entity) {
    return HadithModel(
      id: entity.id,
      hadithNumber: entity.hadithNumber,
      hadithArabic: entity.hadithArabic,
      headingArabic: entity.headingArabic,
      chapterId: entity.chapterId,
      bookSlug: entity.bookSlug,
      volume: entity.volume,
      status: entity.status,
      book: entity.book,
      chapter: entity.chapter,
    );
  }

  Hadith toEntity() {
    return Hadith(
      id: id,
      hadithNumber: hadithNumber,
      hadithArabic: hadithArabic,
      headingArabic: headingArabic,
      chapterId: chapterId,
      bookSlug: bookSlug,
      volume: volume,
      status: status,
      book: book,
      chapter: chapter,
    );
  }
}
