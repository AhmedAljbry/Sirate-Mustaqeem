
import 'package:islamic/Hadith/domain/entities/Chapter.dart';

class ChapterModel extends Chapter {
  const ChapterModel({
    required super.id,
    required super.chapterNumber,
    required super.chapterArabic,
    required super.bookSlug,
  });

  factory ChapterModel.fromJson(Map<String, dynamic> json) {
    return ChapterModel(
      id: json['id'] ?? 0,
      chapterNumber: json['chapterNumber'] ?? '',
      chapterArabic: json['chapterArabic'] ?? '',
      bookSlug: json['bookSlug'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chapterNumber': chapterNumber,
      'chapterArabic': chapterArabic,
      'bookSlug': bookSlug,
    };
  }

  factory ChapterModel.fromEntity(Chapter entity) {
    return ChapterModel(
      id: entity.id,
      chapterNumber: entity.chapterNumber,
      chapterArabic: entity.chapterArabic,
      bookSlug: entity.bookSlug,
    );
  }

  Chapter toEntity() {
    return Chapter(
      id: id,
      chapterNumber: chapterNumber,
      chapterArabic: chapterArabic,
      bookSlug: bookSlug,
    );
  }
}
