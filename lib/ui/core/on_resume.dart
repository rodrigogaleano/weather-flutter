import 'package:flutter/widgets.dart';

/// Runs [onResume] every time the app comes back to the foreground.
///
/// A permission flipped in the system settings is granted while the app is in
/// the background, so returning is the only moment a screen can notice.
class OnResume extends StatefulWidget {
  const OnResume({required this.onResume, required this.child, super.key});

  final VoidCallback onResume;
  final Widget child;

  @override
  State<OnResume> createState() => _OnResumeState();
}

class _OnResumeState extends State<OnResume> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onResume: _handleResume);
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  /// Reads the callback off the current widget, so a rebuild with a new closure
  /// is the one that runs.
  void _handleResume() => widget.onResume();

  @override
  Widget build(BuildContext context) => widget.child;
}
