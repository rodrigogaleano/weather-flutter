import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';
import 'package:weather_flutter/routing/routes.dart';
import 'package:weather_flutter/ui/core/app_version.dart';
import 'package:weather_flutter/ui/core/breakpoints.dart';

const double _contentWidth = 720;
const double _contentPaddingY = 72;

/// Wraps every route with the wide-layout chrome. Below the breakpoint it adds
/// nothing: the mobile top bar differs per screen, so each screen owns its own.
class AppShell extends StatelessWidget {
  const AppShell({required this.child, required this.location, super.key});

  final Widget child;
  final String location;

  @override
  Widget build(BuildContext context) {
    if (!isDesktopWidth(context)) return child;

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            _Sidebar(location: location),
            Expanded(child: _Content(child: child)),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onSearch = location == Routes.search;
    final onSettings = location == Routes.settings;

    return RGSidebar(
      header: RGText.overline(l10n.appTitle.toUpperCase()),
      items: [
        RGNavItem(
          label: l10n.locationsTitle,
          active: !onSearch && !onSettings,
          onTap: () => context.go(Routes.locations),
        ),
        RGNavItem(
          label: l10n.searchTitle,
          active: onSearch,
          onTap: () => context.go(Routes.search),
        ),
        RGNavItem(
          label: l10n.settingsTitle,
          active: onSettings,
          onTap: () => context.go(Routes.settings),
        ),
      ],
      footer: RGText.micro(
        l10n.settingsVersion(appVersion),
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _contentWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: RGSpacing.xxl,
            vertical: _contentPaddingY,
          ),
          child: child,
        ),
      ),
    );
  }
}
