import 'package:geolocator/geolocator.dart';
import 'package:weather_flutter/data/data_sources/geolocation_data_source.dart';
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
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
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
}
