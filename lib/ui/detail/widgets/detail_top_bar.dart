import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';

const double _height = 56;

class DetailTopBar extends StatelessWidget {
  const DetailTopBar({required this.title, super.key});

  final String title;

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
              Flexible(child: RGText.h4(title, maxLines: 1)),
              RGButton.icon(
                icon: Icons.format_list_bulleted,
                tooltip: l10n.locationsTitle,
                onPressed: context.pop,
                variant: RGButtonVariant.text,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
