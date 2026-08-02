import 'package:weather_flutter/domain/location/location_failure.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/utils/result.dart';

abstract class GeolocationDataSource {
  Future<Result<Coordinates, LocationFailure>> currentPosition();
}
