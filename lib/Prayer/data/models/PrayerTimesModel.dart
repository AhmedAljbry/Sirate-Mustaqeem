import 'package:equatable/equatable.dart';
import 'package:islamic/Prayer/domain/entities/PrayerTimes.dart';



class PrayertTimesModel extends Prayertimes {
  const PrayertTimesModel({
    required super.fajr,
    required super.sunrise,
    required super.dhuhr,
    required super.asr,
    required super.sunset,
    required super.maghrib,
    required super.isha,
    required super.imsak,
    required super.midnight,
    required super.firstThird,
    required super.lastThird,
  });

  factory PrayertTimesModel.fromJson(Map<String, dynamic> json) {
    return PrayertTimesModel(
      fajr: json['fajr'] ?? '',
      sunrise: json['sunrise'] ?? '',
      dhuhr: json['dhuhr'] ?? '',
      asr: json['asr'] ?? '',
      sunset: json['sunset'] ?? '',
      maghrib: json['maghrib'] ?? '',
      isha: json['isha'] ?? '',
      imsak: json['imsak'] ?? '',
      midnight: json['midnight'] ?? '',
      firstThird: json['firstThird'] ?? '',
      lastThird: json['lastThird'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fajr': fajr,
      'sunrise': sunrise,
      'dhuhr': dhuhr,
      'asr': asr,
      'sunset': sunset,
      'maghrib': maghrib,
      'isha': isha,
      'imsak': imsak,
      'midnight': midnight,
      'firstThird': firstThird,
      'lastThird': lastThird,
    };
  }

  factory PrayertTimesModel.fromEntity(Prayertimes entity) {
    return PrayertTimesModel(
      fajr: entity.fajr,
      sunrise: entity.sunrise,
      dhuhr: entity.dhuhr,
      asr: entity.asr,
      sunset: entity.sunset,
      maghrib: entity.maghrib,
      isha: entity.isha,
      imsak: entity.imsak,
      midnight: entity.midnight,
      firstThird: entity.firstThird,
      lastThird: entity.lastThird,
    );
  }

  Prayertimes toEntity() {
    return Prayertimes(
      fajr: fajr,
      sunrise: sunrise,
      dhuhr: dhuhr,
      asr: asr,
      sunset: sunset,
      maghrib: maghrib,
      isha: isha,
      imsak: imsak,
      midnight: midnight,
      firstThird: firstThird,
      lastThird: lastThird,
    );
  }
}
