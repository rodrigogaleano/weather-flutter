import 'package:weather_flutter/domain/settings/temperature_unit.dart';

/// Readings are stored in Celsius, so every screen renders through here and a
/// cached reading follows the unit setting without being refetched.
String formatTemperature(double celsius, TemperatureUnit unit) =>
    '${unit.fromCelsius(celsius).round()}°';

String formatTemperatureWithSymbol(double celsius, TemperatureUnit unit) =>
    '${unit.fromCelsius(celsius).round()}${unit.symbol}';
