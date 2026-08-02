import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_flutter/config/dependencies.dart';
import 'package:weather_flutter/main.dart';
import 'package:weather_flutter/ui/locations/widgets/locations_top_bar.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const WeatherApp());
  await tester.pumpAndSettle();
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
}

Brightness _appBrightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(RGSwitch))).brightness;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('opens settings and pops back to locations', (tester) async {
    await _pumpApp(tester);
    await _openSettings(tester);

    expect(find.byType(RGSwitch), findsOneWidget);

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

    await tester.tap(find.byType(RGSwitch));
    await tester.pumpAndSettle();

    expect(_appBrightness(tester), Brightness.dark);
    expect(find.byType(RGSwitch), findsOneWidget);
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
}
