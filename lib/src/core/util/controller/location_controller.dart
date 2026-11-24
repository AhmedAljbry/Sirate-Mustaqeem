import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';

import '../../error/error_code.dart';
import '../../error/failures.dart';

/// Reads the current position only after location access has been granted.
/// Permission prompts are started by an explicit user action in the UI.
Future<Either<LocalFailure, Position>> getCurrentPosition() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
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

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        distanceFilter: 100,
      ),
    );
    return Right(position);
  } catch (_) {
    return Left(_locationFailure(kLocationUnavailable));
  }
}

LocalFailure _locationFailure(Map<String, Object> details) => LocalFailure(
  message: details['message']! as String,
  error: details['errorCode']! as int,
);

Future<void> openLocationSetting() async {
  await Geolocator.openLocationSettings();
}
