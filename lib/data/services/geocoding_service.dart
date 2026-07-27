import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/utils/result.dart';

abstract class GeocodingService {
  Future<Result<List<Location>, WeatherFailure>> search(
    String query, {
    String language,
  });
}
