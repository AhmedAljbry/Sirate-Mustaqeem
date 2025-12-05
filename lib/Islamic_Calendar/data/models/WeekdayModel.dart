import 'package:equatable/equatable.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/Weekday.dart';

class WeekdayModel extends Weekday {
  const WeekdayModel({
    required super.en,
    required super.ar,
  });

  factory WeekdayModel.fromJson(Map<String, dynamic> json) {
    return WeekdayModel(
      en: json['en'] ?? '',
      ar: json['ar'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'en': en,
      'ar': ar,
    };
  }

  factory WeekdayModel.fromEntity(Weekday entity) {
    return WeekdayModel(
      en: entity.en,
      ar: entity.ar,
    );
  }

  Weekday toEntity() {
    return Weekday(
      en: en,
      ar: ar,
    );
  }
}
