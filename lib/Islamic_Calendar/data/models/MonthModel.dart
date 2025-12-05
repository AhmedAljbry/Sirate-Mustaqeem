import 'package:equatable/equatable.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/Month.dart';

class MonthModel extends Month {
  const MonthModel({
    required super.number,
    required super.en,
    required super.ar,
    required super.days,
  });

  factory MonthModel.fromJson(Map<String, dynamic> json) {
    return MonthModel(
      number: json['number'] ?? '',
      en: json['en'] ?? '',
      ar: json['ar'] ?? '',
      days: json['days'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'en': en,
      'ar': ar,
      'days': days,
    };
  }

  factory MonthModel.fromEntity(Month entity) {
    return MonthModel(
      number: entity.number,
      en: entity.en,
      ar: entity.ar,
      days: entity.days,
    );
  }

  Month toEntity() {
    return Month(
      number: number,
      en: en,
      ar: ar,
      days: days,
    );
  }
}
