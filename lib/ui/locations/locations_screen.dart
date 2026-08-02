import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';
import 'package:weather_flutter/routing/routes.dart';

/// Placeholder until the saved locations list lands; it only has to reach
/// settings so the route and its back arrow are exercised.
class LocationsScreen extends StatelessWidget {
  const LocationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RGText.h2(l10n.appTitle),
              const SizedBox(height: RGSpacing.md),
              RGButton.text(
                l10n.settingsTitle,
                onPressed: () => context.go(Routes.settings),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
