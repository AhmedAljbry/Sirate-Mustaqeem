import 'package:equatable/equatable.dart';
import 'package:islamic/Islamic_Calendar/data/models/GregorianDateModel.dart';
import 'package:islamic/Islamic_Calendar/data/models/HijriDateModel.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/DateDetails.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/GregorianDate.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/HijriDate.dart';

class DateDetailsModel extends DateDetails {
  const DateDetailsModel({
    required super.readable,
    required super.timestamp,
    required super.hijri,
    required super.gregorian,
  });

  factory DateDetailsModel.fromJson(Map<String, dynamic> json) {
    return DateDetailsModel(
      readable: json['readable'] ?? '',
      timestamp: json['timestamp'] ?? '',
      hijri: HijriDateModel.fromJson(json['hijri'] ?? {}).toEntity(),
      gregorian: GregorianDateModel.fromJson(json['gregorian'] ?? {}).toEntity(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'readable': readable,
      'timestamp': timestamp,
      'hijri': HijriDateModel.fromEntity(hijri).toJson(),
      'gregorian': GregorianDateModel.fromEntity(gregorian).toJson(),
    };
  }

  factory DateDetailsModel.fromEntity(DateDetails entity) {
    return DateDetailsModel(
      readable: entity.readable,
      timestamp: entity.timestamp,
      hijri: entity.hijri,
      gregorian: entity.gregorian,
    );
  }

  DateDetails toEntity() {
    return DateDetails(
      readable: readable,
      timestamp: timestamp,
      hijri: hijri,
      gregorian: gregorian,
    );
  }
}
