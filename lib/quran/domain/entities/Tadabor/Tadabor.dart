import 'package:equatable/equatable.dart';

class Tadabor extends Equatable
{
  final int id;
  final String sora_name;
  final String reciter_name;
  final String video_url;
  final String image_url;

  Tadabor({required this.id, required this.sora_name, required this.reciter_name, required this.video_url, required this.image_url});


  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        id,
        sora_name,
        reciter_name,
        video_url,
        image_url,
      ];


}