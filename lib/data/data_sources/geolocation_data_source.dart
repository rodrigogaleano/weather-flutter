import 'package:weather_flutter/domain/location/location_access.dart';
import 'package:weather_flutter/domain/location/location_failure.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/utils/result.dart';

abstract class GeolocationDataSource {
  Future<Result<Coordinates, LocationFailure>> currentPosition();

  Future<LocationAccess> access();

  /// Asks the platform, and sends the user to the app's own settings page when
  /// the platform will not ask again. Returns nothing: the settings page leaves
  /// the app, so the answer only arrives on the next [access].
  Future<void> requestAccess();
}
