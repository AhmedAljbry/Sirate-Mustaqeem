import 'package:equatable/equatable.dart';

class Read extends Equatable
{
  final int id;
  final int soar_count;
  final String name;
  final String rewaya;
  final String folder_url;
  final String soar_link;

  Read({required this.id, required this.soar_count, required this.name, required this.rewaya, required this.folder_url, required this.soar_link});


  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        id,
        soar_count,
        name,
        rewaya,
        folder_url,
        soar_link,
      ];


}