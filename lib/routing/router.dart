import 'package:go_router/go_router.dart';
import 'package:weather_flutter/routing/routes.dart';
import 'package:weather_flutter/ui/core/app_shell.dart';
import 'package:weather_flutter/ui/locations/locations_screen.dart';
import 'package:weather_flutter/ui/settings/settings_screen.dart';

GoRouter createRouter() => GoRouter(
  routes: [
    // A shell, not a wrapper inside each screen: it keeps the sidebar outside
    // the nested Navigator, so it stays put while pages animate.
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.matchedLocation, child: child),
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
    ),
  ],
);
