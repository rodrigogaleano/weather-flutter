import 'package:weather_flutter/data/data_sources/weather_cache_local_data_source.dart';
import 'package:weather_flutter/data/data_sources/weather_remote_data_source.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/models/weather_reading.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/utils/result.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  WeatherRepositoryImpl({required this.remote, required this.cache});

  final WeatherRemoteDataSource remote;
  final WeatherCacheLocalDataSource cache;

  @override
  Future<Result<WeatherReading, WeatherFailure>> currentWeather(
    Coordinates coordinates,
  ) async {
    final result = await remote.fetchCurrent(
      latitude: coordinates.latitude,
      longitude: coordinates.longitude,
    );

    switch (result) {
      case Ok(:final value):
        await cache.writeWeather(coordinates, value);
        return Result.ok(WeatherReading(weather: value));
      case Error(:final failure):
        final stored = cache.readWeather(coordinates);
        if (stored == null) return Result.error(failure);
        return Result.ok(WeatherReading(weather: stored, fromCache: true));
    }
  }

  @override
  Future<Result<List<Location>, WeatherFailure>> searchLocations(
    String query, {
    String language = 'en',
  }) {
    return remote.search(query, language: language);
  }
}
