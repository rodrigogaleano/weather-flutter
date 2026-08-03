import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_flutter/config/dependencies.dart';
import 'package:weather_flutter/main.dart';
import 'package:weather_flutter/ui/locations/widgets/locations_top_bar.dart';
import 'package:weather_flutter/ui/settings/settings_screen.dart';

Future<void> _pumpAppAt(WidgetTester tester, Size size) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const WeatherApp());
  await tester.pumpAndSettle();
}

const _desktop = Size(1280, 800);
const _mobile = Size(390, 844);

Duration _settingsTransition(WidgetTester tester) => ModalRoute.of(
  tester.element(find.byType(SettingsScreen)),
)!.transitionDuration;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('wide layouts get the sidebar instead of the top bar', (
    tester,
  ) async {
    await _pumpAppAt(tester, _desktop);

    expect(find.byType(RGSidebar), findsOneWidget);
    expect(find.byType(LocationsTopBar), findsNothing);
  });

  testWidgets('narrow layouts get the top bar instead of the sidebar', (
    tester,
  ) async {
    await _pumpAppAt(tester, _mobile);

    expect(find.byType(LocationsTopBar), findsOneWidget);
    expect(find.byType(RGSidebar), findsNothing);
  });

  testWidgets('the sidebar survives navigating to another route', (
    tester,
  ) async {
    await _pumpAppAt(tester, _desktop);

    await tester.tap(find.widgetWithText(RGNavItem, 'Settings'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(RGSwitch, 'Dark mode'), findsOneWidget);
    // Outside the nested Navigator, so the page changed under it.
    expect(find.byType(RGSidebar), findsOneWidget);
  });

  testWidgets('wide layouts swap the content without a page transition', (
    tester,
  ) async {
    await _pumpAppAt(tester, _desktop);

    await tester.tap(find.widgetWithText(RGNavItem, 'Settings'));
    await tester.pumpAndSettle();

    expect(_settingsTransition(tester), Duration.zero);
  });

  testWidgets('narrow layouts keep the platform push transition', (
    tester,
  ) async {
    await _pumpAppAt(tester, _mobile);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(_settingsTransition(tester), greaterThan(Duration.zero));
  });
}
