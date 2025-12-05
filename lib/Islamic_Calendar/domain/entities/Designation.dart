import 'package:equatable/equatable.dart';

class Designation extends Equatable {
  final String abbreviated;
  final String expanded;

  const Designation({required this.abbreviated, required this.expanded});

  @override
  List<Object?> get props => [abbreviated, expanded];
}