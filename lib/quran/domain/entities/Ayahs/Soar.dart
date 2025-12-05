import 'package:equatable/equatable.dart';

class Soar extends Equatable
{
  final int id;
  final String name;
  final String timing_link;

  Soar({required this.id, required this.name, required this.timing_link});




  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        id,
        name,
        timing_link
      ];


}