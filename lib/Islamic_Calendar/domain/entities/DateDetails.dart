import 'package:equatable/equatable.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/GregorianDate.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/HijriDate.dart';

class DateDetails extends Equatable {
  final String readable;
  final String timestamp;
  final HijriDate hijri;
  final GregorianDate gregorian;

  const DateDetails({
    required this.readable,
    required this.timestamp,
    required this.hijri,
    required this.gregorian,
  });

  @override
  List<Object?> get props => [readable, timestamp, hijri, gregorian];
}