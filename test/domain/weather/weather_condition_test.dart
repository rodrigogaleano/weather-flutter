import 'package:flutter_test/flutter_test.dart';
import 'package:weather_flutter/domain/weather/weather_condition.dart';

void main() {
  group('WeatherCondition.fromWmoCode', () {
    test('maps the single-code conditions', () {
      expect(WeatherCondition.fromWmoCode(0), WeatherCondition.clearSky);
      expect(WeatherCondition.fromWmoCode(1), WeatherCondition.mainlyClear);
      expect(WeatherCondition.fromWmoCode(2), WeatherCondition.partlyCloudy);
      expect(WeatherCondition.fromWmoCode(3), WeatherCondition.overcast);
      expect(WeatherCondition.fromWmoCode(77), WeatherCondition.snowGrains);
      expect(WeatherCondition.fromWmoCode(95), WeatherCondition.thunderstorm);
    });

    test('folds every code of a family onto the same term', () {
      expect(
        [45, 48].map(WeatherCondition.fromWmoCode),
        everyElement(WeatherCondition.fog),
      );
      expect(
        [51, 53, 55].map(WeatherCondition.fromWmoCode),
        everyElement(WeatherCondition.drizzle),
      );
      expect(
        [61, 63, 65].map(WeatherCondition.fromWmoCode),
        everyElement(WeatherCondition.rain),
      );
      expect(
        [71, 73, 75].map(WeatherCondition.fromWmoCode),
        everyElement(WeatherCondition.snow),
      );
      expect(
        [80, 81, 82].map(WeatherCondition.fromWmoCode),
        everyElement(WeatherCondition.rainShowers),
      );
      expect(
        [85, 86].map(WeatherCondition.fromWmoCode),
        everyElement(WeatherCondition.snowShowers),
      );
      expect(
        [96, 99].map(WeatherCondition.fromWmoCode),
        everyElement(WeatherCondition.thunderstormWithHail),
      );
    });

    test('separates freezing precipitation from its liquid counterpart', () {
      expect(
        WeatherCondition.fromWmoCode(56),
        WeatherCondition.freezingDrizzle,
      );
      expect(WeatherCondition.fromWmoCode(66), WeatherCondition.freezingRain);
    });

    test('falls back for codes outside the table', () {
      expect(WeatherCondition.fromWmoCode(-1), WeatherCondition.unknown);
      expect(WeatherCondition.fromWmoCode(4), WeatherCondition.unknown);
      expect(WeatherCondition.fromWmoCode(999), WeatherCondition.unknown);
    });
  });
}
