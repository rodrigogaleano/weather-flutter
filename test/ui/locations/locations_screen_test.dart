import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_flutter/config/dependencies.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';
import 'package:weather_flutter/main.dart';
import 'package:weather_flutter/ui/locations/widgets/dismissible_location_row.dart';
import 'package:weather_flutter/utils/result.dart';

import '../../support/weather_fixtures.dart';

class _MockWeatherRepository extends Mock implements WeatherRepository {}

/// Seeds the store and swaps the network out, then pumps the real app so the
/// DI bootstrap and the router are exercised like the other widget tests.
Future<void> _pumpWith(WidgetTester tester, List<Location> saved) async {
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

  await tester.pumpWidget(const WeatherApp());
  await tester.pumpAndSettle();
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
