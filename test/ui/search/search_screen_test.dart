import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_flutter/config/dependencies.dart';
import 'package:weather_flutter/data/data_sources/geolocation_data_source.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/domain/location/location_access.dart';
import 'package:weather_flutter/domain/location/location_failure.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/models/weather_reading.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/main.dart';
import 'package:weather_flutter/ui/locations/widgets/dismissible_location_row.dart';
import 'package:weather_flutter/ui/search/widgets/search_result_row.dart';
import 'package:weather_flutter/utils/result.dart';

import '../../support/weather_fixtures.dart';

class _MockWeatherRepository extends Mock implements WeatherRepository {}

class _MockGeolocationDataSource extends Mock
    implements GeolocationDataSource {}

const _desktop = Size(1280, 800);
const _mobile = Size(390, 844);

/// Pumps the real app over an empty store, with the geocoder and the sensor
/// swapped out, so the route and the DI bootstrap are exercised too.
Future<void> _pumpApp(
  WidgetTester tester, {
  Size size = _mobile,
  List<Location> results = const [tokyo, delhi],
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  await configureDependencies();

  final weather = _MockWeatherRepository();
  when(() => weather.currentWeather(any())).thenAnswer(
    (_) async => Result<WeatherReading, WeatherFailure>.ok(readingAt(24)),
  );
  when(
    () => weather.searchLocations(any(), language: any(named: 'language')),
  ).thenAnswer((_) async => Result<List<Location>, WeatherFailure>.ok(results));
  await getIt.unregister<WeatherRepository>();
  getIt.registerSingleton<WeatherRepository>(weather);

  final geolocation = _MockGeolocationDataSource();
  when(geolocation.currentPosition).thenAnswer(
    (_) async => const Result<Coordinates, LocationFailure>.error(
      LocationFailure.unavailable,
    ),
  );
  when(geolocation.access).thenAnswer((_) async => LocationAccess.denied);
  await getIt.unregister<GeolocationDataSource>();
  getIt.registerSingleton<GeolocationDataSource>(geolocation);

  await tester.pumpWidget(const WeatherApp());
  await tester.pumpAndSettle();
}

/// Types into the field and lets the debounce elapse. The wait is explicit
/// because a pending timer schedules no frame for `pumpAndSettle` to wait on.
Future<void> _type(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField), query);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => registerFallbackValue(tokyo.coordinates));

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('the top bar reaches the search', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Type a city name to search for its weather.'), findsOne);
  });

  testWidgets('typing lists the cities the geocoder returns', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await _type(tester, 'Tok');

    expect(find.byType(SearchResultRow), findsNWidgets(2));
    expect(find.text('Tokyo'), findsOne);
    expect(find.text('Japan'), findsOne);
  });

  testWidgets('a query with no match explains itself', (tester) async {
    await _pumpApp(tester, results: const []);

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await _type(tester, 'Zephyria');

    expect(find.text('No matches'), findsOne);
    expect(
      find.text(
        "We couldn't find a city called “Zephyria”. Check the spelling and "
        'try again.',
      ),
      findsOne,
    );
  });

  testWidgets('picking a city hands the list back with it on', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await _type(tester, 'Tok');
    await tester.tap(find.text('Tokyo'));
    await tester.pumpAndSettle();

    // The list was rebuilt on the way back, which is what the top-level route
    // buys: the saved city is already loaded.
    expect(find.byType(DismissibleLocationRow), findsOne);
    expect(find.byType(SearchResultRow), findsNothing);
  });

  testWidgets('the empty state leads to the search', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Search a city'));
    await tester.pumpAndSettle();

    expect(find.text('Type a city name to search for its weather.'), findsOne);
  });

  testWidgets('the sidebar carries the search on wide layouts', (tester) async {
    await _pumpApp(tester, size: _desktop);

    await tester.tap(find.widgetWithText(RGNavItem, 'Search'));
    await tester.pumpAndSettle();

    expect(find.byType(SearchResultRow), findsNothing);
    expect(find.text('Type a city name to search for its weather.'), findsOne);
  });
}
