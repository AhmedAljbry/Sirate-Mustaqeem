import 'package:equatable/equatable.dart';

class Qibla extends Equatable {
  final double latitude;
  final double longitude;
  final double direction;

  const Qibla({
    required this.latitude,
    required this.longitude,
    required this.direction,
  });

  factory Qibla.fromJson(Map<String, dynamic> json) {
    return Qibla(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      direction: (json['direction'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'direction': direction,
    };
  }

  @override
  List<Object?> get props => [latitude, longitude, direction];
}
