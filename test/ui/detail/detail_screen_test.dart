import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_flutter/config/dependencies.dart';
import 'package:weather_flutter/data/data_sources/geolocation_data_source.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/domain/location/location_access.dart';
import 'package:weather_flutter/domain/location/location_failure.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/weather_reading.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/main.dart';
import 'package:weather_flutter/ui/core/offline_banner.dart';
import 'package:weather_flutter/ui/detail/widgets/detail_stats.dart';
import 'package:weather_flutter/ui/locations/widgets/dismissible_location_row.dart';
import 'package:weather_flutter/utils/result.dart';

import '../../support/weather_fixtures.dart';

class _MockWeatherRepository extends Mock implements WeatherRepository {}

class _MockGeolocationDataSource extends Mock
    implements GeolocationDataSource {}

Future<_MockWeatherRepository> _pumpApp(
  WidgetTester tester, {
  Result<Coordinates, LocationFailure> position = const Result.error(
    LocationFailure.unavailable,
  ),
}) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    'flutter.locations.saved': jsonEncode([tokyo.toJson()]),
  });
  await configureDependencies();

  final weather = _MockWeatherRepository();
  when(() => weather.currentWeather(any())).thenAnswer(
    (_) async => Result<WeatherReading, WeatherFailure>.ok(readingAt(24)),
  );
  await getIt.unregister<WeatherRepository>();
  getIt.registerSingleton<WeatherRepository>(weather);

  final geolocation = _MockGeolocationDataSource();
  when(geolocation.currentPosition).thenAnswer((_) async => position);
  when(geolocation.access).thenAnswer((_) async => LocationAccess.denied);
  await getIt.unregister<GeolocationDataSource>();
  getIt.registerSingleton<GeolocationDataSource>(geolocation);

  await tester.pumpWidget(const WeatherApp());
  await tester.pumpAndSettle();

  return weather;
}

void main() {
  setUpAll(() => registerFallbackValue(here));

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('a saved row opens the reading it shows', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Tokyo'));
    await tester.pumpAndSettle();

    expect(find.byType(DetailStats), findsOne);
    expect(find.text('Clear sky'), findsOne);
    expect(find.byType(DismissibleLocationRow), findsNothing);
  });

  testWidgets('the top bar goes back to the list', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Tokyo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Locations'));
    await tester.pumpAndSettle();

    expect(find.byType(DismissibleLocationRow), findsOne);
    expect(find.byType(DetailStats), findsNothing);
  });

  testWidgets('the device row opens its own reading', (tester) async {
    await _pumpApp(tester, position: const Result.ok(here));

    await tester.tap(find.text('My location'));
    await tester.pumpAndSettle();

    expect(find.byType(DetailStats), findsOne);
    expect(find.text('My location'), findsOne);
  });

  testWidgets('cached readings say so, and stop saying it once fresh', (
    tester,
  ) async {
    final weather = await _pumpApp(tester);
    when(() => weather.currentWeather(any())).thenAnswer(
      (_) async => Result<WeatherReading, WeatherFailure>.ok(
        readingAt(24, fromCache: true),
      ),
    );

    await tester.tap(find.text('Tokyo'));
    await tester.pumpAndSettle();

    expect(find.byType(OfflineBanner), findsOne);

    when(() => weather.currentWeather(any())).thenAnswer(
      (_) async => Result<WeatherReading, WeatherFailure>.ok(readingAt(26)),
    );
    await tester.fling(find.byType(DetailStats), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.byType(OfflineBanner), findsNothing);
  });

  testWidgets('pulling down reads the weather again', (tester) async {
    final weather = await _pumpApp(tester);

    await tester.tap(find.text('Tokyo'));
    await tester.pumpAndSettle();
    clearInteractions(weather);

    await tester.fling(find.byType(DetailStats), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    verify(() => weather.currentWeather(tokyo.coordinates)).called(1);
  });
}
