import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/routing/routes.dart';
import 'package:weather_flutter/ui/core/app_shell.dart';
import 'package:weather_flutter/ui/core/breakpoints.dart';
import 'package:weather_flutter/ui/detail/detail_screen.dart';
import 'package:weather_flutter/ui/locations/locations_screen.dart';
import 'package:weather_flutter/ui/search/search_screen.dart';
import 'package:weather_flutter/ui/settings/settings_screen.dart';

/// On wide layouts the sidebar swaps the content in place, so a page slide
/// would animate a stack that the user never pushed. Narrow layouts keep the
/// platform transition: there the same navigation really is a push.
Page<void> _page(BuildContext context, GoRouterState state, Widget child) {
  if (isDesktopWidth(context)) {
    return NoTransitionPage(key: state.pageKey, child: child);
  }
  return MaterialPage(key: state.pageKey, child: child);
}

Coordinates? _coordinates(GoRouterState state) {
  final query = state.uri.queryParameters;
  final latitude = double.tryParse(query[Routes.latitudeParameter] ?? '');
  final longitude = double.tryParse(query[Routes.longitudeParameter] ?? '');
  if (latitude == null || longitude == null) return null;

  return Coordinates(latitude: latitude, longitude: longitude);
}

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
          pageBuilder: (context, state) =>
              _page(context, state, const LocationsScreen()),
          routes: [
            GoRoute(
              path: Routes.settingsSegment,
              pageBuilder: (context, state) =>
                  _page(context, state, const SettingsScreen()),
            ),
            GoRoute(
              path: Routes.detailSegment,
              redirect: (context, state) =>
                  _coordinates(state) == null ? Routes.locations : null,
              pageBuilder: (context, state) => _page(
                context,
                state,
                DetailScreen(coordinates: _coordinates(state)!),
              ),
            ),
          ],
        ),
        GoRoute(
          path: Routes.search,
          pageBuilder: (context, state) =>
              _page(context, state, const SearchScreen()),
        ),
      ],
    ),
  ],
);
