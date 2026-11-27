import 'package:equatable/equatable.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/Designation.dart';

class DesignationModel extends Designation {
  const DesignationModel({
    required super.abbreviated,
    required super.expanded,
  });

  factory DesignationModel.fromJson(Map<String, dynamic> json) {
    return DesignationModel(
      abbreviated: json['abbreviated'] ?? '',
      expanded: json['expanded'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'abbreviated': abbreviated,
      'expanded': expanded,
    };
  }

  factory DesignationModel.fromEntity(Designation entity) {
    return DesignationModel(
      abbreviated: entity.abbreviated,
      expanded: entity.expanded,
    );
  }

  Designation toEntity() {
    return Designation(
      abbreviated: abbreviated,
      expanded: expanded,
    );
  }
}
