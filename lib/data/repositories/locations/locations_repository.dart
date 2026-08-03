import 'package:weather_flutter/domain/location/location_access.dart';
import 'package:weather_flutter/domain/location/location_failure.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/utils/result.dart';

/// Serves both the places the user picked and the one the device is standing
/// on. Only the latter returns a `Result`: the saved list is a synchronous
/// local cache, so there is no failure a caller could act on.
abstract class LocationsRepository {
  List<Location> get saved;

  Future<Result<Coordinates, LocationFailure>> currentPosition();

  Future<LocationAccess> locationAccess();

  /// May leave the app for the system settings, so the outcome only shows up
  /// on the next [locationAccess].
  Future<void> requestLocationAccess();

  /// Sends the user to the system settings, the only place a granted permission
  /// can be taken back.
  Future<void> openLocationSettings();

  /// Idempotent by coordinates, so adding the same place twice is a no-op.
  Future<void> save(Location location);

  Future<void> remove(Location location);
}
