import 'package:go_router/go_router.dart';
import 'package:weather_flutter/routing/routes.dart';
import 'package:weather_flutter/ui/locations/locations_screen.dart';
import 'package:weather_flutter/ui/settings/settings_screen.dart';

GoRouter createRouter() => GoRouter(
  routes: [
    GoRoute(
      path: Routes.locations,
      builder: (context, state) => const LocationsScreen(),
      routes: [
        GoRoute(
          path: Routes.settingsSegment,
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
  ],
);
