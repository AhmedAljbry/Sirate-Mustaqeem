import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';

import '../../error/error_code.dart';
import '../../error/failures.dart';

/// Reads the current position only after location access has been granted.
/// Falls back to the device's last known position if GPS cannot lock quickly
/// (e.g. indoors or in Airplane Mode).
Future<Either<LocalFailure, Position>> getCurrentPosition() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      final lastKnown = await _safeLastKnownPosition();
      if (lastKnown != null) return Right(lastKnown);
      return Left(_locationFailure(kLocationDisable));
    }

    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.deniedForever) {
      return Left(_locationFailure(kLocationDisableForever));
    }
    if (permission != LocationPermission.always &&
        permission != LocationPermission.whileInUse) {
      return Left(_locationFailure(kLocationPermissionDenied));
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          distanceFilter: 100,
          timeLimit: Duration(seconds: 6),
        ),
      );
      return Right(position);
    } catch (_) {
      final lastKnown = await _safeLastKnownPosition();
      if (lastKnown != null) return Right(lastKnown);
      return Left(_locationFailure(kLocationUnavailable));
    }
  } catch (_) {
    final lastKnown = await _safeLastKnownPosition();
    if (lastKnown != null) return Right(lastKnown);
    return Left(_locationFailure(kLocationUnavailable));
  }
}

Future<Position?> _safeLastKnownPosition() async {
  try {
    return await Geolocator.getLastKnownPosition();
  } catch (_) {
    return null;
  }
}

LocalFailure _locationFailure(Map<String, Object> details) => LocalFailure(
  message: details['message']! as String,
  error: details['errorCode']! as int,
);

Future<void> openLocationSetting() async {
  await Geolocator.openLocationSettings();
}
