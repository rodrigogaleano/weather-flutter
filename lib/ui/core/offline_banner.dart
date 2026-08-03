import 'package:flutter/material.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';
import 'package:weather_flutter/ui/core/breakpoints.dart';

const double _dotSize = 5;

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final content = Row(
      children: [
        Container(
          width: _dotSize,
          height: _dotSize,
          decoration: BoxDecoration(
            color: scheme.onSurfaceVariant,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: RGSpacing.sm),
        Flexible(
          child: RGText.caption(
            AppLocalizations.of(context).offlineBanner,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    if (isDesktopWidth(context)) {
      return Padding(
        padding: const EdgeInsets.only(bottom: RGSpacing.lg),
        child: content,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border.symmetric(
          horizontal: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: RGSpacing.lg,
          vertical: RGSpacing.sm,
        ),
        child: content,
      ),
    );
  }
}
