import 'package:islamic/Prayer/domain/entities/Qibla.dart';


class QiblaModel extends Qibla {
  const QiblaModel({
    required super.latitude,
    required super.longitude,
    required super.direction,
  });

  factory QiblaModel.fromJson(Map<String, dynamic> json) {
    return QiblaModel(
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      direction: (json['direction'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'direction': direction,
    };
  }

  factory QiblaModel.fromEntity(Qibla entity) {
    return QiblaModel(
      latitude: entity.latitude,
      longitude: entity.longitude,
      direction: entity.direction,
    );
  }

  Qibla toEntity() {
    return Qibla(
      latitude: latitude,
      longitude: longitude,
      direction: direction,
    );
  }
}
