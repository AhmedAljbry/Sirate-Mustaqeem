import 'package:equatable/equatable.dart';

class Month extends Equatable {
  final String number;
  final String en;
  final String ar;
  final int days;

  const Month({required this.number, required this.en, required this.ar, required this.days});

  @override
  List<Object?> get props => [number, en, ar, days];
}