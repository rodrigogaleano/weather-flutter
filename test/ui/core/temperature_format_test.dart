import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter/domain/settings/temperature_unit.dart';
import 'package:weather_flutter/ui/core/temperature_format.dart';

void main() {
  group('formatTemperature', () {
    test('rounds to the nearest degree', () {
      expect(formatTemperature(24.4, TemperatureUnit.celsius), '24°');
      expect(formatTemperature(24.5, TemperatureUnit.celsius), '25°');
    });

    test('converts before rounding', () {
      expect(formatTemperature(37, TemperatureUnit.fahrenheit), '99°');
      expect(formatTemperature(0, TemperatureUnit.fahrenheit), '32°');
    });

    test('keeps the sign of a negative reading', () {
      expect(formatTemperature(-8.4, TemperatureUnit.celsius), '-8°');
      expect(formatTemperature(-0.4, TemperatureUnit.celsius), '0°');
    });
  });

  group('formatTemperatureWithSymbol', () {
    test('appends the unit symbol', () {
      expect(
        formatTemperatureWithSymbol(24, TemperatureUnit.celsius),
        '24°C',
      );
      expect(
        formatTemperatureWithSymbol(0, TemperatureUnit.fahrenheit),
        '32°F',
      );
    });
  });
}
