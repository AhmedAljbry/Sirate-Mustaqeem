import 'package:equatable/equatable.dart';
import 'package:islamic/Hadith/domain/entities/Books.dart';
import 'package:islamic/Hadith/domain/entities/Chapter.dart';
// تحتاج لتعريف كلاس Book

class Hadith extends Equatable {
  final int id;
  final int hadithNumber;
  final String hadithArabic;
  final String headingArabic;
  final int chapterId;
  final String bookSlug;
  final String volume;
  final String status;
  final Book book;  // الكائن المرتبط بالكتاب
  final Chapter chapter;  // الكائن المرتبط بالفصل

  const Hadith({
    required this.id,
    required this.hadithNumber,
    required this.hadithArabic,
    required this.headingArabic,
    required this.chapterId,
    required this.bookSlug,
    required this.volume,
    required this.status,
    required this.book,
    required this.chapter,
  });

  @override
  List<Object?> get props => [
    id,
    hadithNumber,
    hadithArabic,
    headingArabic,
    chapterId,
    bookSlug,
    volume,
    status,
    book,
    chapter,
  ];
}
