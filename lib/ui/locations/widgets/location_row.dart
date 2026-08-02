import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/domain/models/location_weather.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';
import 'package:weather_flutter/ui/core/temperature_format.dart';
import 'package:weather_flutter/ui/core/weather_condition_label.dart';
import 'package:weather_flutter/ui/settings/settings_cubit.dart';

class LocationRow extends StatelessWidget {
  const LocationRow({required this.entry, super.key});

  final LocationWeather entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final unit = context.watch<SettingsCubit>().state.temperatureUnit;
    final weather = entry.weather;

    return RGListRow(
      title: entry.location.name,
      subtitle: l10n.locationsRowSummary(
        weather.condition.label(l10n),
        formatTemperature(weather.maxTemperature, unit),
        formatTemperature(weather.minTemperature, unit),
      ),
      caption: l10n
          .locationsRowUpdated(DateFormat.Hm(locale).format(weather.observedAt))
          .toUpperCase(),
      trailing: RGText.h2(formatTemperature(weather.temperature, unit)),
    );
  }
}
