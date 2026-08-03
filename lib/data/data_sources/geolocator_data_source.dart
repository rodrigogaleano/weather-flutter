import 'package:geolocator/geolocator.dart';
import 'package:weather_flutter/data/data_sources/geolocation_data_source.dart';
import 'package:weather_flutter/domain/location/location_access.dart';
import 'package:weather_flutter/domain/location/location_failure.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/utils/result.dart';

const _timeLimit = Duration(seconds: 10);

class GeolocatorDataSource implements GeolocationDataSource {
  @override
  Future<Result<Coordinates, LocationFailure>> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const Result.error(LocationFailure.permissionDenied);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      // The first load of the list is what raises the system prompt.
      permission = await Geolocator.requestPermission();
    }
    if (_accessOf(permission) == LocationAccess.denied) {
      return const Result.error(LocationFailure.permissionDenied);
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: _timeLimit,
        ),
      );
      return Result.ok(
        Coordinates(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
    } on Exception {
      return const Result.error(LocationFailure.unavailable);
    }
  }

  @override
  Future<LocationAccess> access() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.denied;
    }
    return _accessOf(await Geolocator.checkPermission());
  }

  @override
  Future<void> requestAccess() async {
    if (_accessOf(await Geolocator.requestPermission()) ==
        LocationAccess.granted) {
      return;
    }
    // The platform is done asking, so the toggle is the only way left.
    await openSettings();
  }

  @override
  Future<void> openSettings() async {
    try {
      await Geolocator.openAppSettings();
    } on Exception {
      // The web has no page to open: there the browser owns the permission,
      // and its address bar is where it is taken back.
    }
  }

  LocationAccess _accessOf(LocationPermission permission) =>
      permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever
      ? LocationAccess.denied
      : LocationAccess.granted;
}
