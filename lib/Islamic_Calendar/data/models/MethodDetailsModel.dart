import 'package:equatable/equatable.dart';
import 'package:islamic/Islamic_Calendar/data/models/LocationModel.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/Location.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/MethodDetails.dart';

class MethodDetailsModel extends MethodDetails {
  const MethodDetailsModel({
    required super.id,
    required super.name,
    required super.params,
    required super.location,
  });

  factory MethodDetailsModel.fromJson(Map<String, dynamic> json) {
    return MethodDetailsModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      params: json['params'] ?? {},
      location: LocationModel.fromJson(json['location'] ?? {}).toEntity(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'params': params,
      'location': LocationModel.fromEntity(location).toJson(),
    };
  }

  factory MethodDetailsModel.fromEntity(MethodDetails entity) {
    return MethodDetailsModel(
      id: entity.id,
      name: entity.name,
      params: entity.params,
      location: entity.location,
    );
  }

  MethodDetails toEntity() {
    return MethodDetails(
      id: id,
      name: name,
      params: params,
      location: location,
    );
  }
}
