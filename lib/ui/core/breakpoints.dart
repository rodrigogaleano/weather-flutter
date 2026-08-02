import 'package:flutter/widgets.dart';

const double desktopBreakpoint = 1280;

/// Asks the window, not the enclosing box: once the desktop shell adds its
/// 240px sidebar, a LayoutBuilder inside the content would read narrow and
/// flip the screen back to the mobile layout.
bool isDesktopWidth(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= desktopBreakpoint;
