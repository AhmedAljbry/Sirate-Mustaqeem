import 'package:equatable/equatable.dart';

// كيان يمثل العنصر الفردي في التفسير
class TafsirItem extends Equatable {
  final int id;
  final int suraId;
  final int tafsirId;
  final String url;
  final String name;

  const TafsirItem({
    required this.id,
    required this.suraId,
    required this.tafsirId,
    required this.url,
    required this.name,
  });

  @override
  List<Object?> get props => [id, suraId, tafsirId, url, name];
}

// كيان يمثل السورة مع قائمة العناصر الخاصة بها
