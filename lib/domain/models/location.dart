import 'package:equatable/equatable.dart';

class Location extends Equatable {
  const Location({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.region,
    this.country,
  });

  final String name;
  final double latitude;
  final double longitude;

  /// Open-Meteo's `admin1`: the first-level area, e.g. `California`.
  final String? region;

  final String? country;

  @override
  List<Object?> get props => [name, latitude, longitude, region, country];
}
