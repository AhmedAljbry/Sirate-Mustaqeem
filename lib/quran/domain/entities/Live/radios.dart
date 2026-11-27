import 'package:equatable/equatable.dart';

class Radios extends Equatable
{
  final int id;
  final String name;
  final String url;
  final String recent_date;

  Radios({ required this.id, required this.name, required this.url,required this.recent_date,});

  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        id,
        name,
        url,
        recent_date
      ];


}