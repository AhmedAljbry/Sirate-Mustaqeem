import 'package:equatable/equatable.dart';

class Tv extends Equatable
{
  final int id;
  final String name;
  final String url;

  Tv({required this.id, required this.name, required this.url});

  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        id,
        name,
        url
      ];


}