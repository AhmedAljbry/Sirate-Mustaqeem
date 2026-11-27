import 'package:equatable/equatable.dart';

class Weekday extends Equatable {
  final String en;
  final String ar;

  const Weekday({required this.en, required this.ar});

  @override
  List<Object?> get props => [en, ar];
}