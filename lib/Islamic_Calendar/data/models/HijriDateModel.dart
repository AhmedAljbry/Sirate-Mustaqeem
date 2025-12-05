import 'package:equatable/equatable.dart';
import 'package:islamic/Islamic_Calendar/data/models/DesignationModel.dart';
import 'package:islamic/Islamic_Calendar/data/models/MonthModel.dart';
import 'package:islamic/Islamic_Calendar/data/models/WeekdayModel.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/HijriDate.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/Weekday.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/Month.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/Designation.dart';

class HijriDateModel extends HijriDate {
  const HijriDateModel({
    required super.date,
    required super.format,
    required super.day,
    required super.weekday,
    required super.month,
    required super.year,
    required super.designation,
  });

  factory HijriDateModel.fromJson(Map<String, dynamic> json) {
    return HijriDateModel(
      date: json['date'] ?? '',
      format: json['format'] ?? '',
      day: json['day'] ?? '',
      weekday: WeekdayModel.fromJson(json['weekday'] ?? {}).toEntity(),
      month: MonthModel.fromJson(json['month'] ?? {}).toEntity(),
      year: json['year'] ?? '',
      designation: DesignationModel.fromJson(json['designation'] ?? {}).toEntity(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'format': format,
      'day': day,
      'weekday': WeekdayModel.fromEntity(weekday).toJson(),
      'month': MonthModel.fromEntity(month).toJson(),
      'year': year,
      'designation': DesignationModel.fromEntity(designation).toJson(),
    };
  }

  factory HijriDateModel.fromEntity(HijriDate entity) {
    return HijriDateModel(
      date: entity.date,
      format: entity.format,
      day: entity.day,
      weekday: entity.weekday,
      month: entity.month,
      year: entity.year,
      designation: entity.designation,
    );
  }

  HijriDate toEntity() {
    return HijriDate(
      date: date,
      format: format,
      day: day,
      weekday: weekday,
      month: month,
      year: year,
      designation: designation,
    );
  }
}
