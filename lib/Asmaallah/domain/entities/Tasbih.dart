import 'package:equatable/equatable.dart';

class Tasbih extends Equatable {
  final int id;
  final String name;
  final int counter;

  const Tasbih({
    required this.id,
    required this.name,
    required this.counter,
  });

  @override
  List<Object?> get props => [id, name, counter];
}
