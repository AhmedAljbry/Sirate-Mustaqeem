import 'package:equatable/equatable.dart';

class Ayah extends Equatable
{
 final int ayahid;
 final String polygon;
 final String start_time;
 final String end_time;
 final String page;

  Ayah({required this.ayahid, required this.polygon, required this.start_time, required this.end_time, required this.page});

  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        ayahid,
        start_time,
        end_time,
        page,
      ];

}