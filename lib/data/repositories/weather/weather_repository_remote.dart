import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/data/services/geocoding_service.dart';
import 'package:weather_flutter/data/services/weather_service.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/utils/result.dart';

class WeatherRepositoryRemote implements WeatherRepository {
  WeatherRepositoryRemote({
    required this.weatherService,
    required this.geocodingService,
  });

  final WeatherService weatherService;
  final GeocodingService geocodingService;

  @override
  Future<Result<CurrentWeather, WeatherFailure>> currentWeather(
    Location location,
  ) {
    return weatherService.fetchCurrent(
      latitude: location.latitude,
      longitude: location.longitude,
    );
  }

  @override
  Future<Result<List<Location>, WeatherFailure>> searchLocations(
    String query, {
    String language = 'en',
  }) {
    return geocodingService.search(query, language: language);
  }
}
