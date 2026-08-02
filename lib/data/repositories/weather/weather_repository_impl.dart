import 'package:weather_flutter/data/data_sources/weather_remote_data_source.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/utils/result.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  WeatherRepositoryImpl({required this.remote});

  final WeatherRemoteDataSource remote;

  @override
  Future<Result<CurrentWeather, WeatherFailure>> currentWeather(
    Coordinates coordinates,
  ) {
    return remote.fetchCurrent(
      latitude: coordinates.latitude,
      longitude: coordinates.longitude,
    );
  }

  @override
  Future<Result<List<Location>, WeatherFailure>> searchLocations(
    String query, {
    String language = 'en',
  }) {
    return remote.search(query, language: language);
  }
}
