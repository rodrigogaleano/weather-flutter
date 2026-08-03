import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';
import 'package:weather_flutter/routing/routes.dart';

const double _height = 56;

class LocationsTopBar extends StatelessWidget {
  const LocationsTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      child: SizedBox(
        height: _height,
        child: Padding(
          padding: const EdgeInsets.only(
            left: RGSpacing.lg,
            right: RGSpacing.md,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RGText.overline(l10n.appTitle.toUpperCase()),
              Row(
                children: [
                  RGButton.icon(
                    icon: Icons.search,
                    tooltip: l10n.searchTitle,
                    onPressed: () => context.go(Routes.search),
                    variant: RGButtonVariant.text,
                  ),
                  RGButton.icon(
                    icon: Icons.settings_outlined,
                    tooltip: l10n.settingsTitle,
                    onPressed: () => context.go(Routes.settings),
                    variant: RGButtonVariant.text,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
