import 'package:equatable/equatable.dart';

class RecentReads extends Equatable
{
  final int id;
  final String name;
  final String letter ;
  final List<Letter> moshaf;

  RecentReads({required this.id, required this.name, required this.letter, required this.moshaf});
  @override

  List<Object?> get props =>
      [
        id,
        name,
        letter,
        moshaf,
      ];
}

class Letter extends Equatable
{
 final int id;
 final String  name;
 final String server;
 final int surah_total;
 final int moshaf_type;
 final String surah_list;

  Letter({required this.id, required this.name, required this.server, required this.surah_total, required this.moshaf_type, required this.surah_list});
  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        id,
        name,
        server,
        surah_total,
        moshaf_type,
        surah_list,
      ];

}