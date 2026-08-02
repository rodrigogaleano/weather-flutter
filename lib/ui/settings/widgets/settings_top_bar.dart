import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';

const double _height = 56;

class SettingsTopBar extends StatelessWidget {
  const SettingsTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: RGSpacing.md),
        child: Align(
          alignment: Alignment.centerLeft,
          child: RGButton.icon(
            icon: Icons.arrow_back,
            tooltip: AppLocalizations.of(context).back,
            onPressed: context.pop,
            variant: RGButtonVariant.text,
          ),
        ),
      ),
    );
  }
}
