import 'package:flutter/material.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/domain/models/current_weather.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';

class DetailStats extends StatelessWidget {
  const DetailStats({required this.weather, super.key});

  final CurrentWeather weather;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Stat(
            label: l10n.detailHumidity,
            value: RGText.h3(l10n.detailHumidityValue(weather.humidity)),
          ),
          _Stat(
            label: l10n.detailWind,
            value: _WindSpeed(speed: weather.windSpeed),
            leading: true,
          ),
          _Stat(
            label: l10n.detailUvIndex,
            value: RGText.h3('${weather.uvIndex.round()}'),
            leading: true,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.leading = false});

  final String label;
  final Widget value;
  final bool leading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Expanded(
      child: Container(
        padding: EdgeInsets.only(
          left: leading ? RGSpacing.md : 0,
          right: RGSpacing.md,
        ),
        decoration: leading
            ? BoxDecoration(
                border: Border(
                  left: BorderSide(color: scheme.outlineVariant),
                ),
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RGText.overline(
              label.toUpperCase(),
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: RGSpacing.sm),
            value,
          ],
        ),
      ),
    );
  }
}

class _WindSpeed extends StatelessWidget {
  const _WindSpeed({required this.speed});

  final double speed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Text.rich(
      TextSpan(
        style: RGTextStyles.h3.copyWith(color: scheme.onSurface),
        children: [
          TextSpan(text: '${speed.round()}'),
          TextSpan(
            text: ' ${AppLocalizations.of(context).detailWindUnit}',
            style: RGTextStyles.caption.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
