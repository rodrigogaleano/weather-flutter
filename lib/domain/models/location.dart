import 'package:equatable/equatable.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/utils/json.dart';

class Location extends Equatable {
  const Location({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.region,
    this.country,
  });

  /// Throws [FormatException] on a malformed entry, like the network parsing
  /// does, so the caller decides what a corrupted store means.
  factory Location.fromJson(Object? json) {
    final object = jsonObject(json);
    return Location(
      name: jsonString(object['name']),
      latitude: jsonNumber(object['latitude']).toDouble(),
      longitude: jsonNumber(object['longitude']).toDouble(),
      region: jsonStringOrNull(object['region']),
      country: jsonStringOrNull(object['country']),
    );
  }

  final String name;
  final double latitude;
  final double longitude;

  /// Open-Meteo's `admin1`: the first-level area, e.g. `California`.
  final String? region;

  final String? country;

  Coordinates get coordinates =>
      Coordinates(latitude: latitude, longitude: longitude);

  Map<String, dynamic> toJson() => {
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
    'region': region,
    'country': country,
  };

  /// Two entries for the same spot are the same place whatever the geocoder
  /// called them, so the saved list dedupes on coordinates alone.
  bool isSameSpot(Location other) =>
      latitude == other.latitude && longitude == other.longitude;

  @override
  List<Object?> get props => [name, latitude, longitude, region, country];
}
