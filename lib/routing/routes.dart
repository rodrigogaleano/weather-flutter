import 'package:weather_flutter/domain/models/coordinates.dart';

abstract final class Routes {
  static const String locations = '/';

  /// Declared relative to [locations] so that navigating to [settings] builds
  /// a two-page stack and the back arrow pops instead of replacing the root.
  static const String settingsSegment = 'settings';

  static const String settings = '$locations$settingsSegment';

  /// Top-level, unlike [settings]: every way in and out of the search is a
  /// `go`, which replaces the stack, so [locations] is rebuilt on the way back
  /// and a city saved from here is already on the list.
  static const String search = '/search';

  static const String detailSegment = 'location';

  static const String detail = '$locations$detailSegment';

  /// The spot travels in the query rather than in a passed object, so the
  /// screen survives a reload and the link can be shared.
  static String detailPath(Coordinates coordinates) => Uri(
    path: detail,
    queryParameters: {
      latitudeParameter: '${coordinates.latitude}',
      longitudeParameter: '${coordinates.longitude}',
    },
  ).toString();

  static const String latitudeParameter = 'lat';

  static const String longitudeParameter = 'lon';
}
