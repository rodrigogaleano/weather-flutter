import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/config/dependencies.dart';
import 'package:weather_flutter/domain/location/location_access.dart';
import 'package:weather_flutter/domain/settings/app_language.dart';
import 'package:weather_flutter/domain/settings/temperature_unit.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';
import 'package:weather_flutter/ui/core/app_version.dart';
import 'package:weather_flutter/ui/core/breakpoints.dart';
import 'package:weather_flutter/ui/core/on_resume.dart';
import 'package:weather_flutter/ui/settings/location_access_cubit.dart';
import 'package:weather_flutter/ui/settings/settings_cubit.dart';
import 'package:weather_flutter/ui/settings/widgets/settings_top_bar.dart';

const double _desktopControlWidth = 360;

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final desktop = isDesktopWidth(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (!desktop) const SettingsTopBar(),
            Expanded(child: _Body(desktop: desktop)),
            if (!desktop) const _VersionFootnote(),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context) {
    // On wide layouts the width cap and the page padding come from AppShell.
    return SingleChildScrollView(
      padding: desktop
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(
              RGSpacing.lg,
              RGSpacing.sm,
              RGSpacing.lg,
              0,
            ),
      child: _Sections(desktop: desktop),
    );
  }
}

class _Sections extends StatelessWidget {
  const _Sections({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SettingsCubit>();
    final state = context.watch<SettingsCubit>().state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RGText.h2(l10n.settingsTitle),
        const SizedBox(height: RGSpacing.xl),
        RGSectionHeader(l10n.settingsAppearance),
        _Control(
          desktop: desktop,
          // Spans the full content width so the toggle lands on the same
          // vertical as the section hairlines; the selects read as form
          // fields and stay capped.
          capWidth: false,
          child: RGSwitch(
            // Reads the effective brightness so the switch is right whether
            // the stored mode is system, light, or dark.
            value: Theme.of(context).brightness == Brightness.dark,
            onChanged: (isDark) =>
                cubit.setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light),
            label: l10n.settingsDarkMode,
          ),
        ),
        const SizedBox(height: RGSpacing.lg),
        RGSectionHeader(l10n.settingsUnits),
        _Control(
          desktop: desktop,
          child: RGSelect<TemperatureUnit>(
            value: state.temperatureUnit,
            options: [
              RGSelectOption(
                value: TemperatureUnit.celsius,
                label: l10n.settingsUnitCelsius,
              ),
              RGSelectOption(
                value: TemperatureUnit.fahrenheit,
                label: l10n.settingsUnitFahrenheit,
              ),
            ],
            onChanged: cubit.setTemperatureUnit,
          ),
        ),
        const SizedBox(height: RGSpacing.lg),
        RGSectionHeader(l10n.settingsLanguage),
        _Control(
          desktop: desktop,
          child: RGSelect<AppLanguage>(
            // Falls back to the device locale so the trigger names a language
            // instead of showing a placeholder before the first choice.
            value:
                state.language ??
                AppLanguage.fromLanguageCode(
                  Localizations.localeOf(context).languageCode,
                ),
            options: [
              for (final language in AppLanguage.values)
                RGSelectOption(value: language, label: language.endonym),
            ],
            onChanged: cubit.setLanguage,
          ),
        ),
        const SizedBox(height: RGSpacing.lg),
        RGSectionHeader(l10n.settingsPermissions),
        _LocationAccessSwitch(desktop: desktop),
      ],
    );
  }
}

/// The mockup has no section for this. Without it, refusing the permission and
/// keeping a saved place leaves no screen in the app that mentions location.
class _LocationAccessSwitch extends StatelessWidget {
  const _LocationAccessSwitch({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocProvider(
      create: (_) {
        final cubit = getIt<LocationAccessCubit>();
        unawaited(cubit.refresh());
        return cubit;
      },
      child: Builder(
        builder: (context) => OnResume(
          onResume: () =>
              unawaited(context.read<LocationAccessCubit>().refresh()),
          child: BlocBuilder<LocationAccessCubit, LocationAccess>(
            builder: (context, access) => _Control(
              desktop: desktop,
              capWidth: false,
              // The value is the platform's answer, never a local flip: a
              // toggle only opens the settings, and the switch catches up when
              // the app comes back. Disabled until that first answer arrives,
              // so it never starts off and jumps.
              child: RGSwitch(
                value: access == LocationAccess.granted,
                enabled: access != LocationAccess.unknown,
                onChanged: (_) =>
                    unawaited(context.read<LocationAccessCubit>().toggle()),
                label: l10n.settingsLocation,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Control extends StatelessWidget {
  const _Control({
    required this.desktop,
    required this.child,
    this.capWidth = true,
  });

  final bool desktop;
  final Widget child;
  final bool capWidth;

  @override
  Widget build(BuildContext context) {
    final padded = Padding(
      padding: const EdgeInsets.only(top: RGSpacing.md),
      child: child,
    );

    if (!desktop || !capWidth) return padded;

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _desktopControlWidth),
        child: padded,
      ),
    );
  }
}

class _VersionFootnote extends StatelessWidget {
  const _VersionFootnote();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        RGSpacing.lg,
        RGSpacing.md,
        RGSpacing.lg,
        RGSpacing.lg,
      ),
      child: RGText.micro(
        AppLocalizations.of(context).settingsVersion(appVersion),
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        textAlign: TextAlign.center,
      ),
    );
  }
}
