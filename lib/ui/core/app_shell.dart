import 'package:flutter/material.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/ui/core/breakpoints.dart';

const double _contentWidth = 720;
const double _contentPaddingY = 72;
const double _sidebarWidth = 240;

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
            const SizedBox(width: _sidebarWidth),
            Expanded(child: _Content(child: child)),
          ],
        ),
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
