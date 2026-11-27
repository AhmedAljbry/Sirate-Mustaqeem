import 'package:equatable/equatable.dart';

// كيان يمثل سورة واحدة
class Surah extends Equatable {
  final int id;
  final String name;
  final int startPage;
  final int endPage;
  final int makkia; // 1 إذا كانت مكية، 0 إذا كانت مدنية
  final int type; // نوع السورة (يمكن استخدامه لأغراض أخرى)

  const Surah({
    required this.id,
    required this.name,
    required this.startPage,
    required this.endPage,
    required this.makkia,
    required this.type,
  });

  @override
  List<Object?> get props => [id, name, startPage, endPage, makkia, type];
}

// كيان يمثل قائمة السور
class Suwar extends Equatable {
  final List<Surah> suwar;

  const Suwar({required this.suwar});

  @override
  List<Object?> get props => [suwar];
}