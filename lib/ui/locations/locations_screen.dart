import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/config/dependencies.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';
import 'package:weather_flutter/routing/routes.dart';
import 'package:weather_flutter/ui/core/breakpoints.dart';
import 'package:weather_flutter/ui/core/offline_banner.dart';
import 'package:weather_flutter/ui/core/on_resume.dart';
import 'package:weather_flutter/ui/locations/locations_cubit.dart';
import 'package:weather_flutter/ui/locations/locations_state.dart';
import 'package:weather_flutter/ui/locations/widgets/dismissible_location_row.dart';
import 'package:weather_flutter/ui/locations/widgets/location_row.dart';
import 'package:weather_flutter/ui/locations/widgets/locations_top_bar.dart';

class LocationsScreen extends StatelessWidget {
  const LocationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final desktop = isDesktopWidth(context);

    return BlocProvider(
      create: (_) {
        final cubit = getIt<LocationsCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: Builder(
        builder: (context) => OnResume(
          // Coming back is both when a permission granted in the system
          // settings lands and when the readings are stalest.
          onResume: () => unawaited(context.read<LocationsCubit>().load()),
          child: Scaffold(
            body: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!desktop) const LocationsTopBar(),
                  const _Banner(),
                  Expanded(
                    child: Padding(
                      // On wide layouts the page padding comes from AppShell.
                      padding: desktop
                          ? EdgeInsets.zero
                          : const EdgeInsets.symmetric(
                              horizontal: RGSpacing.lg,
                            ),
                      child: _Body(desktop: desktop),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    final offline = context.select<LocationsCubit, bool>(
      (cubit) => cubit.state.isOffline,
    );

    return offline ? const OfflineBanner() : const SizedBox.shrink();
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context) {
    // No spinner: the design system has none and the mockup draws no loading
    // state. A refresh keeps the rows it already has, so only the very first
    // load shows nothing, and only until the first response.
    return BlocBuilder<LocationsCubit, LocationsState>(
      builder: (context, state) {
        if (state.status == LocationsStatus.failure) {
          return const _LoadFailure();
        }
        if (state.current != null || state.locations.isNotEmpty) {
          return _List(state: state, desktop: desktop);
        }
        if (state.isEmpty) {
          return state.permissionDenied
              ? const _PermissionDenied()
              : const _Empty();
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.state, required this.desktop});

  final LocationsState state;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = state.current;

    return ListView(
      padding: EdgeInsets.only(top: desktop ? 0 : RGSpacing.lg),
      children: [
        if (desktop) ...[
          RGText.h2(l10n.locationsTitle),
          const SizedBox(height: RGSpacing.lg),
        ],
        // Outside the Dismissible: there is nothing to delete about where the
        // device is standing.
        if (current != null && state.currentSpot != null)
          LocationRow(
            title: l10n.locationsCurrent,
            coordinates: state.currentSpot!,
            weather: current,
          ),
        for (final entry in state.locations)
          DismissibleLocationRow(key: ValueKey(entry.location), entry: entry),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: RGEmptyState(
        title: l10n.locationsEmptyTitle,
        message: l10n.locationsEmptyMessage,
        action: const _SearchCityButton(),
      ),
    );
  }
}

class _PermissionDenied extends StatelessWidget {
  const _PermissionDenied();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: RGEmptyState(
        overline: l10n.locationsPermissionOverline,
        title: l10n.locationsPermissionTitle,
        message: l10n.locationsPermissionMessage,
        // The mockup offers the search alone. The permission keeps a way back
        // under it, since this screen is where a refusal is felt.
        action: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _SearchCityButton(),
            const SizedBox(height: RGSpacing.sm),
            RGButton.text(
              l10n.locationsAllow,
              onPressed: context.read<LocationsCubit>().requestAccess,
            ),
          ],
        ),
        footnote: l10n.locationsPermissionFootnote,
      ),
    );
  }
}

class _SearchCityButton extends StatelessWidget {
  const _SearchCityButton();

  @override
  Widget build(BuildContext context) => RGButton.filled(
    AppLocalizations.of(context).locationsSearchCity,
    onPressed: () => context.go(Routes.search),
  );
}

/// The mockup draws no load failure, so it borrows the empty state's shape and
/// adds the retry the other states do not need.
class _LoadFailure extends StatelessWidget {
  const _LoadFailure();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: RGEmptyState(
        title: l10n.locationsErrorTitle,
        message: l10n.locationsErrorMessage,
        action: RGButton.filled(
          l10n.locationsRetry,
          onPressed: context.read<LocationsCubit>().load,
        ),
      ),
    );
  }
}
