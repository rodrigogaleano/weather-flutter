abstract final class Routes {
  static const String locations = '/';

  /// Declared relative to [locations] so that navigating to [settings] builds
  /// a two-page stack and the back arrow pops instead of replacing the root.
  static const String settingsSegment = 'settings';

  static const String settings = '$locations$settingsSegment';
}
