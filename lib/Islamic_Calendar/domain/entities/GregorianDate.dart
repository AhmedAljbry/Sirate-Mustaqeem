import 'package:equatable/equatable.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/Designation.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/Month.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/Weekday.dart';

class GregorianDate extends Equatable {
  final String date;
  final String format;
  final String day;
  final Weekday weekday;
  final Month month;
  final String year;
  final Designation designation;
  final bool lunarSighting;

  const GregorianDate({
    required this.date,
    required this.format,
    required this.day,
    required this.weekday,
    required this.month,
    required this.year,
    required this.designation,
    required this.lunarSighting,
  });

  @override
  List<Object?> get props => [date, format, day, weekday, month, year, designation, lunarSighting];
}