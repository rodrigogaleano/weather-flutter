import 'package:weather_flutter/domain/models/location.dart';

abstract class LocationsLocalDataSource {
  /// Empty when nothing was ever saved, and also when the store is unreadable.
  List<Location> readSaved();

  Future<void> writeSaved(List<Location> locations);
}
