import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';
import 'package:weather_flutter/routing/routes.dart';

/// The back arrow and the field in one row, as the mockup draws them: on narrow
/// layouts the field is the screen's title.
class SearchTopBar extends StatelessWidget {
  const SearchTopBar({required this.field, super.key});

  final Widget field;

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
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          RGSpacing.sm,
          RGSpacing.sm,
          RGSpacing.md,
          RGSpacing.sm,
        ),
        child: Row(
          children: [
            RGButton.icon(
              icon: Icons.arrow_back,
              tooltip: l10n.back,
              // Not a pop: the search is a top-level route, so leaving it
              // rebuilds the list with whatever was just saved.
              onPressed: () => context.go(Routes.locations),
              variant: RGButtonVariant.text,
            ),
            const SizedBox(width: RGSpacing.xs),
            Expanded(child: field),
          ],
        ),
      ),
    );
  }
}
