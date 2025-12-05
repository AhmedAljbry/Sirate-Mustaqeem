import 'package:equatable/equatable.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/Location.dart';

class MethodDetails extends Equatable {
  final int id;
  final String name;
  final Map<String, dynamic> params;
  final Location location;

  const MethodDetails({
    required this.id,
    required this.name,
    required this.params,
    required this.location,
  });

  @override
  List<Object?> get props => [id, name, params, location];
}