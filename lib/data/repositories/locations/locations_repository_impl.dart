import 'package:weather_flutter/data/data_sources/locations_local_data_source.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository.dart';
import 'package:weather_flutter/domain/models/location.dart';

class LocationsRepositoryImpl implements LocationsRepository {
  LocationsRepositoryImpl({required this.local});

  final LocationsLocalDataSource local;

  @override
  List<Location> get saved => local.readSaved();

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
