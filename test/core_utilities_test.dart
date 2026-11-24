import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:sirat_e_mustaqeem/src/core/util/controller/timing_controller.dart';
import 'package:sirat_e_mustaqeem/src/core/util/location_display.dart';
import 'package:sirat_e_mustaqeem/src/features/home/controller/home_controller.dart';

void main() {
  group('location display', () {
    test('shows city and country without coordinates', () {
      expect(
        cityCountryFromPlacemark(Placemark(locality: 'Aden', country: 'Yemen')),
        'Aden, Yemen',
      );
    });

    test('uses the country when the placemark name is coordinates', () {
      expect(
        cityCountryFromPlacemark(
          Placemark(name: '15.3694, 44.1910', country: 'Yemen'),
        ),
        'Yemen',
      );
    });

    test('recognizes coordinate strings', () {
      expect(looksLikeCoordinates('15.3694, 44.1910'), isTrue);
      expect(looksLikeCoordinates('Aden, Yemen'), isFalse);
    });
  });

  group('prayer time formatting', () {
    test('formats midnight and noon using twelve-hour time', () {
      expect(convertTimeTo12HourFormat('00:05'), '12:05 AM');
      expect(convertTimeTo12HourFormat('12:00'), '12:00 PM');
      expect(convertTimeTo12HourFormat('13:07'), '1:07 PM');
    });

    test('formats countdown values with leading zeroes', () {
      expect(
        convertDurationCountdown(
          const Duration(hours: 1, minutes: 2, seconds: 3),
        ),
        '01:02:03',
      );
    });
  });

  test(
    'keeps each prayer name and local clock time for alarm scheduling',
    () async {
      expect(
        await loadLocalNotification([
          {'Fajr': '05:10'},
          {'Dhuhr': '12:25'},
          {'Asr': '15:40'},
          {'Maghrib': '18:05'},
          {'Isha': '19:30'},
        ]),
        [
          {'id': 0, 'title': 'Fajr', 'time': '05:10'},
          {'id': 1, 'title': 'Dhuhr', 'time': '12:25'},
          {'id': 2, 'title': 'Asr', 'time': '15:40'},
          {'id': 3, 'title': 'Maghrib', 'time': '18:05'},
          {'id': 4, 'title': 'Isha', 'time': '19:30'},
        ],
      );
    },
  );
}
