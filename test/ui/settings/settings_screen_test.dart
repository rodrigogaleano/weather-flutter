import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_flutter/config/dependencies.dart';
import 'package:weather_flutter/data/data_sources/geolocation_data_source.dart';
import 'package:weather_flutter/domain/location/location_access.dart';
import 'package:weather_flutter/domain/location/location_failure.dart';
import 'package:weather_flutter/main.dart';
import 'package:weather_flutter/ui/locations/widgets/locations_top_bar.dart';
import 'package:weather_flutter/utils/result.dart';

class _MockGeolocationDataSource extends Mock
    implements GeolocationDataSource {}

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const WeatherApp());
  await tester.pumpAndSettle();
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
}

// Two switches share the screen now, so each is found through its own label.
final Finder _darkModeSwitch = find.widgetWithText(RGSwitch, 'Dark mode');
final Finder _locationSwitch = find.widgetWithText(RGSwitch, 'Location');

bool _isOn(WidgetTester tester, Finder switchFinder) =>
    tester.widget<RGSwitch>(switchFinder).value;

Brightness _appBrightness(WidgetTester tester) =>
    Theme.of(tester.element(_darkModeSwitch)).brightness;

void main() {
  late _MockGeolocationDataSource geolocation;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();

    geolocation = _MockGeolocationDataSource();
    when(geolocation.access).thenAnswer((_) async => LocationAccess.denied);
    when(geolocation.requestAccess).thenAnswer((_) async {});
    when(
      geolocation.currentPosition,
    ).thenAnswer((_) async => const Result.error(LocationFailure.unavailable));
    await getIt.unregister<GeolocationDataSource>();
    getIt.registerSingleton<GeolocationDataSource>(geolocation);
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('opens settings and pops back to locations', (tester) async {
    await _pumpApp(tester);
    await _openSettings(tester);

    expect(_darkModeSwitch, findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.byType(RGSwitch), findsNothing);
    expect(find.byType(LocationsTopBar), findsOneWidget);
  });

  testWidgets('toggling dark mode repaints the app without leaving the '
      'screen', (tester) async {
    await _pumpApp(tester);
    await _openSettings(tester);

    expect(_appBrightness(tester), Brightness.light);

    await tester.tap(_darkModeSwitch);
    await tester.pumpAndSettle();

    expect(_appBrightness(tester), Brightness.dark);
    expect(_darkModeSwitch, findsOneWidget);
  });

  testWidgets('picking a language retranslates the screen', (tester) async {
    await _pumpApp(tester);
    await _openSettings(tester);

    // RGSectionHeader uppercases its label.
    expect(find.text('LANGUAGE'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Português'));
    await tester.pumpAndSettle();

    expect(find.text('IDIOMA'), findsOneWidget);
    expect(find.text('LANGUAGE'), findsNothing);
  });

  testWidgets('a refused location permission reads as off', (tester) async {
    await _pumpApp(tester);
    await _openSettings(tester);

    // RGSectionHeader uppercases its label.
    expect(find.text('PERMISSIONS'), findsOneWidget);
    expect(_isOn(tester, _locationSwitch), isFalse);
  });

  testWidgets('switching it on asks for access and rereads it', (tester) async {
    await _pumpApp(tester);
    await _openSettings(tester);
    when(geolocation.access).thenAnswer((_) async => LocationAccess.granted);

    await tester.tap(_locationSwitch);
    await tester.pumpAndSettle();

    expect(_isOn(tester, _locationSwitch), isTrue);
    verify(geolocation.requestAccess).called(1);
  });

  testWidgets('switching it off leaves for the settings, which is the only '
      'place that can revoke it', (tester) async {
    when(geolocation.access).thenAnswer((_) async => LocationAccess.granted);
    when(geolocation.openSettings).thenAnswer((_) async {});
    await _pumpApp(tester);
    await _openSettings(tester);

    await tester.tap(_locationSwitch);
    await tester.pumpAndSettle();

    verify(geolocation.openSettings).called(1);
    verifyNever(geolocation.requestAccess);
    // Still granted until the user actually flips it over there.
    expect(_isOn(tester, _locationSwitch), isTrue);
  });

  testWidgets('returning from the system settings updates the switch', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openSettings(tester);
    when(geolocation.access).thenAnswer((_) async => LocationAccess.granted);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(_isOn(tester, _locationSwitch), isTrue);
  });
}
