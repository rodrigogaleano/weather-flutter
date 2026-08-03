import 'package:weather_flutter/domain/location/location_access.dart';
import 'package:weather_flutter/domain/location/location_failure.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/utils/result.dart';

abstract class GeolocationDataSource {
  Future<Result<Coordinates, LocationFailure>> currentPosition();

  Future<LocationAccess> access();

  /// Asks the platform, and falls back to [openSettings] when it will not ask
  /// again. Returns nothing: the settings page leaves the app, so the answer
  /// only arrives on the next [access].
  Future<void> requestAccess();

  /// Opens the app's own page in the system settings — the only place a granted
  /// permission can be taken back.
  Future<void> openSettings();
}
