import 'package:weather_flutter/data/api/api_failure.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';

WeatherFailure weatherFailureOf(ApiFailure failure) => switch (failure) {
  ApiFailure.network => WeatherFailure.network,
  ApiFailure.badResponse => WeatherFailure.badResponse,
  ApiFailure.unknown => WeatherFailure.unknown,
};
