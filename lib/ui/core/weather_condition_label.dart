import 'package:weather_flutter/domain/weather/weather_condition.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';

/// The enum is domain data and stays free of copy; the wording is UI and lives
/// in the ARB files, same split as the language endonyms.
extension WeatherConditionLabel on WeatherCondition {
  String label(AppLocalizations l10n) => switch (this) {
    WeatherCondition.clearSky => l10n.conditionClearSky,
    WeatherCondition.mainlyClear => l10n.conditionMainlyClear,
    WeatherCondition.partlyCloudy => l10n.conditionPartlyCloudy,
    WeatherCondition.overcast => l10n.conditionOvercast,
    WeatherCondition.fog => l10n.conditionFog,
    WeatherCondition.drizzle => l10n.conditionDrizzle,
    WeatherCondition.freezingDrizzle => l10n.conditionFreezingDrizzle,
    WeatherCondition.rain => l10n.conditionRain,
    WeatherCondition.freezingRain => l10n.conditionFreezingRain,
    WeatherCondition.snow => l10n.conditionSnow,
    WeatherCondition.snowGrains => l10n.conditionSnowGrains,
    WeatherCondition.rainShowers => l10n.conditionRainShowers,
    WeatherCondition.snowShowers => l10n.conditionSnowShowers,
    WeatherCondition.thunderstorm => l10n.conditionThunderstorm,
    WeatherCondition.thunderstormWithHail => l10n.conditionThunderstormWithHail,
    WeatherCondition.unknown => l10n.conditionUnknown,
  };
}
