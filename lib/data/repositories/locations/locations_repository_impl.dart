import 'package:weather_flutter/data/data_sources/geolocation_data_source.dart';
import 'package:weather_flutter/data/data_sources/locations_local_data_source.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository.dart';
import 'package:weather_flutter/domain/location/location_access.dart';
import 'package:weather_flutter/domain/location/location_failure.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/utils/result.dart';

class LocationsRepositoryImpl implements LocationsRepository {
  LocationsRepositoryImpl({required this.local, required this.geolocation});

  final LocationsLocalDataSource local;
  final GeolocationDataSource geolocation;

  @override
  List<Location> get saved => local.readSaved();

  @override
  Future<Result<Coordinates, LocationFailure>> currentPosition() =>
      geolocation.currentPosition();

  @override
  Future<LocationAccess> locationAccess() => geolocation.access();

  @override
  Future<void> requestLocationAccess() => geolocation.requestAccess();

  @override
  Future<void> openLocationSettings() => geolocation.openSettings();

  @override
  Future<void> save(Location location) async {
    final current = local.readSaved();
    if (current.any(location.isSameSpot)) return;
    await local.writeSaved([...current, location]);
  }

  @override
  Future<void> remove(Location location) async {
    final current = local.readSaved();
    await local.writeSaved([
      for (final saved in current)
        if (!saved.isSameSpot(location)) saved,
    ]);
  }
}
