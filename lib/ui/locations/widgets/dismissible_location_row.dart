import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/domain/models/location_weather.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';
import 'package:weather_flutter/ui/locations/locations_cubit.dart';
import 'package:weather_flutter/ui/locations/widgets/location_row.dart';

const double _actionWidth = 112;

class DismissibleLocationRow extends StatelessWidget {
  const DismissibleLocationRow({required this.entry, super.key});

  final LocationWeather entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<LocationsCubit>();

    return Dismissible(
      key: ValueKey(entry.location),
      direction: DismissDirection.endToStart,
      background: const _DeleteBackground(),
      // The confirm pops null when the barrier is tapped, which reads the same
      // as cancelling.
      confirmDismiss: (_) async =>
          await showRGDialog<bool>(
            context,
            dialog: RGDialog.confirm(
              title: l10n.locationsDeleteTitle,
              message: l10n.locationsDeleteMessage(entry.location.name),
              confirmLabel: l10n.locationsDeleteConfirm,
              cancelLabel: l10n.cancel,
              isDestructive: true,
            ),
          ) ??
          false,
      onDismissed: (_) => cubit.remove(entry.location),
      child: LocationRow(
        title: entry.location.name,
        coordinates: entry.location.coordinates,
        weather: entry.weather,
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: _actionWidth,
        color: scheme.inverseSurface,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.delete_outline,
              size: 18,
              color: scheme.onInverseSurface,
            ),
            const SizedBox(height: RGSpacing.xs),
            RGText.overline(
              AppLocalizations.of(context).locationsDelete.toUpperCase(),
              color: scheme.onInverseSurface,
            ),
          ],
        ),
      ),
    );
  }
}
