import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/config/dependencies.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';
import 'package:weather_flutter/ui/core/breakpoints.dart';
import 'package:weather_flutter/ui/core/offline_banner.dart';
import 'package:weather_flutter/ui/core/temperature_format.dart';
import 'package:weather_flutter/ui/core/weather_condition_label.dart';
import 'package:weather_flutter/ui/detail/detail_cubit.dart';
import 'package:weather_flutter/ui/detail/detail_state.dart';
import 'package:weather_flutter/ui/detail/widgets/detail_stats.dart';
import 'package:weather_flutter/ui/detail/widgets/detail_top_bar.dart';
import 'package:weather_flutter/ui/settings/settings_cubit.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({required this.coordinates, super.key});

  final Coordinates coordinates;

  @override
  Widget build(BuildContext context) {
    final desktop = isDesktopWidth(context);

    return BlocProvider(
      create: (_) {
        final cubit = getIt<DetailCubit>();
        unawaited(cubit.load(coordinates));
        return cubit;
      },
      child: Builder(
        builder: (context) => Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!desktop) const _TopBar(),
                const _Banner(),
                Expanded(
                  child: Padding(
                    padding: desktop
                        ? EdgeInsets.zero
                        : const EdgeInsets.symmetric(horizontal: RGSpacing.lg),
                    child: _Body(coordinates: coordinates, desktop: desktop),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _title(BuildContext context, DetailState state) =>
    state.location?.name ?? AppLocalizations.of(context).locationsCurrent;

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DetailCubit>().state;

    return DetailTopBar(title: _title(context, state));
  }
}

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    final offline = context.select<DetailCubit, bool>(
      (cubit) => cubit.state.isOffline,
    );

    return offline ? const OfflineBanner() : const SizedBox.shrink();
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.coordinates, required this.desktop});

  final Coordinates coordinates;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DetailCubit, DetailState>(
      builder: (context, state) {
        final weather = state.weather;
        if (weather == null) {
          return state.status == DetailStatus.failure
              ? _LoadFailure(coordinates: coordinates)
              : const SizedBox.shrink();
        }

        final scheme = Theme.of(context).colorScheme;

        return ScrollConfiguration(
          behavior: const _DragAnywhere(),
          child: RefreshIndicator(
            onRefresh: () => context.read<DetailCubit>().load(coordinates),
            color: scheme.onSurface,
            backgroundColor: scheme.surface,
            child: _Reading(
              title: _title(context, state),
              weather: weather,
              desktop: desktop,
            ),
          ),
        );
      },
    );
  }
}

class _DragAnywhere extends MaterialScrollBehavior {
  const _DragAnywhere();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    ...super.dragDevices,
    PointerDeviceKind.mouse,
  };
}

class _Reading extends StatelessWidget {
  const _Reading({
    required this.title,
    required this.weather,
    required this.desktop,
  });

  final String title;
  final CurrentWeather weather;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final unit = context.watch<SettingsCubit>().state.temperatureUnit;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(top: desktop ? 0 : RGSpacing.xl),
      children: [
        if (desktop) ...[
          RGText.h2(title),
          const SizedBox(height: RGSpacing.lg),
        ],
        RGText.display(formatTemperature(weather.temperature, unit)),
        const SizedBox(height: RGSpacing.sm),
        RGText.bodyL(weather.condition.label(l10n)),
        const SizedBox(height: RGSpacing.md),
        RGText.caption(
          l10n.detailRange(
            formatTemperature(weather.maxTemperature, unit),
            formatTemperature(weather.minTemperature, unit),
          ),
          color: muted,
        ),
        const SizedBox(height: RGSpacing.xs),
        RGText.micro(
          l10n
              .locationsRowUpdated(
                DateFormat.Hm(locale).format(weather.observedAt),
              )
              .toUpperCase(),
          color: muted,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: RGSpacing.xl),
          child: RGDivider(),
        ),
        RGText.overline(l10n.detailSection.toUpperCase()),
        const SizedBox(height: RGSpacing.md),
        DetailStats(weather: weather),
      ],
    );
  }
}

class _LoadFailure extends StatelessWidget {
  const _LoadFailure({required this.coordinates});

  final Coordinates coordinates;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: RGEmptyState(
        title: l10n.locationsErrorTitle,
        message: l10n.locationsErrorMessage,
        action: RGButton.filled(
          l10n.locationsRetry,
          onPressed: () => context.read<DetailCubit>().load(coordinates),
        ),
      ),
    );
  }
}
