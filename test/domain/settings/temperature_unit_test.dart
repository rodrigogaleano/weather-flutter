import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter/domain/settings/temperature_unit.dart';

void main() {
  group('fromCelsius', () {
    test('returns the value untouched for celsius', () {
      expect(TemperatureUnit.celsius.fromCelsius(24), 24);
      expect(TemperatureUnit.celsius.fromCelsius(-8.5), -8.5);
    });

    test('converts the reference points to fahrenheit', () {
      expect(TemperatureUnit.fahrenheit.fromCelsius(0), 32);
      expect(TemperatureUnit.fahrenheit.fromCelsius(100), 212);
      expect(TemperatureUnit.fahrenheit.fromCelsius(-40), -40);
    });

    test('keeps the fraction so rounding stays with the caller', () {
      expect(TemperatureUnit.fahrenheit.fromCelsius(37), closeTo(98.6, 1e-9));
    });
  });

  group('symbol', () {
    test('names the degree of each unit', () {
      expect(TemperatureUnit.celsius.symbol, '°C');
      expect(TemperatureUnit.fahrenheit.symbol, '°F');
    });
  });
}
