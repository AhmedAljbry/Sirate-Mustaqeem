import 'package:equatable/equatable.dart';

class Riwaya extends Equatable {
  final int id;
  final String name;

  const Riwaya({
    required this.id,
    required this.name,
  });

  @override
  List<Object?> get props => [id, name];
}
