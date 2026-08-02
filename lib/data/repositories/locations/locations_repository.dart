import 'package:weather_flutter/domain/models/location.dart';

/// Returns no `Result`: the saved list is a synchronous local cache, so there
/// is no failure a caller could act on.
abstract class LocationsRepository {
  List<Location> get saved;

  /// Idempotent by coordinates, so adding the same place twice is a no-op.
  Future<void> save(Location location);

  Future<void> remove(Location location);
}
