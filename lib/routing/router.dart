import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:weather_flutter/routing/routes.dart';
import 'package:weather_flutter/ui/core/app_shell.dart';
import 'package:weather_flutter/ui/core/breakpoints.dart';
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
