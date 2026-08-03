import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_flutter/config/dependencies.dart';
import 'package:weather_flutter/data/data_sources/geolocation_data_source.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/domain/location/location_access.dart';
import 'package:weather_flutter/domain/location/location_failure.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/main.dart';
import 'package:weather_flutter/ui/locations/widgets/dismissible_location_row.dart';
import 'package:weather_flutter/ui/locations/widgets/location_row.dart';
import 'package:weather_flutter/utils/result.dart';

import '../../support/weather_fixtures.dart';

class _MockWeatherRepository extends Mock implements WeatherRepository {}

class _MockGeolocationDataSource extends Mock
    implements GeolocationDataSource {}

/// Seeds the store and swaps the network and the sensor out, then pumps the
/// real app so the DI bootstrap and the router are exercised like the other
/// widget tests.
Future<_MockGeolocationDataSource> _pumpWith(
  WidgetTester tester,
  List<Location> saved, {
  Result<Coordinates, LocationFailure> position = const Result.error(
    LocationFailure.unavailable,
  ),
}) async {
  SharedPreferences.setMockInitialValues({
    'flutter.locations.saved': jsonEncode([
      for (final location in saved) location.toJson(),
    ]),
  });
  await configureDependencies();

  final weather = _MockWeatherRepository();
  when(() => weather.currentWeather(any())).thenAnswer(
    (_) async => Result<CurrentWeather, WeatherFailure>.ok(weatherAt(24)),
  );
  await getIt.unregister<WeatherRepository>();
  getIt.registerSingleton<WeatherRepository>(weather);

  final geolocation = _MockGeolocationDataSource();
  when(geolocation.currentPosition).thenAnswer((_) async => position);
  when(geolocation.access).thenAnswer((_) async => LocationAccess.denied);
  when(geolocation.requestAccess).thenAnswer((_) async {});
  await getIt.unregister<GeolocationDataSource>();
  getIt.registerSingleton<GeolocationDataSource>(geolocation);

  await tester.pumpWidget(const WeatherApp());
  await tester.pumpAndSettle();

  return geolocation;
}

void main() {
  setUpAll(() => registerFallbackValue(tokyo.coordinates));

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('lists a row per saved location', (tester) async {
    await _pumpWith(tester, [tokyo, delhi]);

    expect(find.byType(DismissibleLocationRow), findsNWidgets(2));
    expect(find.text('Tokyo'), findsOneWidget);
    expect(find.text('Delhi'), findsOneWidget);
  });

  testWidgets('shows the empty state when nothing is saved', (tester) async {
    await _pumpWith(tester, const []);

    expect(find.text('No locations yet'), findsOneWidget);
    expect(find.byType(DismissibleLocationRow), findsNothing);
  });

  testWidgets('a refused permission replaces the empty state', (tester) async {
    await _pumpWith(
      tester,
      const [],
      position: const Result.error(LocationFailure.permissionDenied),
    );

    expect(find.text('Permission denied'), findsOneWidget);
    expect(find.text('No locations yet'), findsNothing);
  });

  testWidgets('allowing from the denial screen loads the position', (
    tester,
  ) async {
    final geolocation = await _pumpWith(
      tester,
      const [],
      position: const Result.error(LocationFailure.permissionDenied),
    );
    when(
      geolocation.currentPosition,
    ).thenAnswer((_) async => const Result.ok(here));

    await tester.tap(find.text('Allow location'));
    await tester.pumpAndSettle();

    expect(find.text('My location'), findsOneWidget);
    expect(find.text('Permission denied'), findsNothing);
  });

  testWidgets('returning to the app rereads a permission granted outside', (
    tester,
  ) async {
    final geolocation = await _pumpWith(
      tester,
      const [],
      position: const Result.error(LocationFailure.permissionDenied),
    );
    when(
      geolocation.currentPosition,
    ).thenAnswer((_) async => const Result.ok(here));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('My location'), findsOneWidget);
  });

  testWidgets('the device position leads the list, undeletable', (
    tester,
  ) async {
    await _pumpWith(tester, [tokyo], position: const Result.ok(here));

    expect(find.text('My location'), findsOneWidget);
    expect(find.byType(LocationRow), findsNWidgets(2));
    expect(find.byType(DismissibleLocationRow), findsOneWidget);
  });

  testWidgets('a refused permission with rows shows no denial', (tester) async {
    await _pumpWith(
      tester,
      [tokyo],
      position: const Result.error(LocationFailure.permissionDenied),
    );

    expect(find.text('Permission denied'), findsNothing);
    expect(find.byType(DismissibleLocationRow), findsOneWidget);
  });

  testWidgets('swiping a row asks before deleting it', (tester) async {
    await _pumpWith(tester, [tokyo, delhi]);

    await tester.drag(find.text('Tokyo'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Remove location'), findsOneWidget);
    expect(find.byType(DismissibleLocationRow), findsNWidgets(2));
  });

  testWidgets('cancelling the dialog keeps the row', (tester) async {
    await _pumpWith(tester, [tokyo, delhi]);

    await tester.drag(find.text('Tokyo'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(DismissibleLocationRow), findsNWidgets(2));
    expect(find.text('Tokyo'), findsOneWidget);
  });

  testWidgets('confirming the dialog drops the row', (tester) async {
    await _pumpWith(tester, [tokyo, delhi]);

    await tester.drag(find.text('Tokyo'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(find.byType(DismissibleLocationRow), findsOneWidget);
    expect(find.text('Tokyo'), findsNothing);
    expect(find.text('Delhi'), findsOneWidget);
  });
}
