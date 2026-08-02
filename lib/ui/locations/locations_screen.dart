import 'package:flutter/material.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';
import 'package:weather_flutter/ui/core/breakpoints.dart';
import 'package:weather_flutter/ui/locations/widgets/locations_top_bar.dart';

/// Placeholder until the saved locations list lands; only the top bar and the
/// title are real, so the route and its navigation are exercised.
class LocationsScreen extends StatelessWidget {
  const LocationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final desktop = isDesktopWidth(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!desktop) const LocationsTopBar(),
            Expanded(
              child: Padding(
                // On wide layouts the page padding comes from AppShell.
                padding: desktop
                    ? EdgeInsets.zero
                    : const EdgeInsets.fromLTRB(
                        RGSpacing.lg,
                        RGSpacing.lg,
                        RGSpacing.lg,
                        0,
                      ),
                child: RGText.h2(l10n.locationsTitle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
