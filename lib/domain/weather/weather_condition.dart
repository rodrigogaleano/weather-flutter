/// WMO 4677 codes, folded down to the terms the UI names. The codes separate
/// light from dense drizzle; the screens do not.
enum WeatherCondition {
  clearSky,
  mainlyClear,
  partlyCloudy,
  overcast,
  fog,
  drizzle,
  freezingDrizzle,
  rain,
  freezingRain,
  snow,
  snowGrains,
  rainShowers,
  snowShowers,
  thunderstorm,
  thunderstormWithHail,
  unknown;

  static WeatherCondition fromWmoCode(int code) => switch (code) {
    0 => clearSky,
    1 => mainlyClear,
    2 => partlyCloudy,
    3 => overcast,
    45 || 48 => fog,
    51 || 53 || 55 => drizzle,
    56 || 57 => freezingDrizzle,
    61 || 63 || 65 => rain,
    66 || 67 => freezingRain,
    71 || 73 || 75 => snow,
    77 => snowGrains,
    80 || 81 || 82 => rainShowers,
    85 || 86 => snowShowers,
    95 => thunderstorm,
    96 || 99 => thunderstormWithHail,
    _ => unknown,
  };
}
