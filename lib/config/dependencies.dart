import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_flutter/data/api/api_client.dart';
import 'package:weather_flutter/data/data_sources/geolocation_data_source.dart';
import 'package:weather_flutter/data/data_sources/geolocator_data_source.dart';
import 'package:weather_flutter/data/data_sources/locations_local_data_source.dart';
import 'package:weather_flutter/data/data_sources/open_meteo_remote_data_source.dart';
import 'package:weather_flutter/data/data_sources/settings_local_data_source.dart';
import 'package:weather_flutter/data/data_sources/shared_preferences_local_data_source.dart';
import 'package:weather_flutter/data/data_sources/weather_cache_local_data_source.dart';
import 'package:weather_flutter/data/data_sources/weather_remote_data_source.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository_impl.dart';
import 'package:weather_flutter/data/repositories/settings/settings_repository.dart';
import 'package:weather_flutter/data/repositories/settings/settings_repository_impl.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository_impl.dart';
import 'package:weather_flutter/ui/detail/detail_cubit.dart';
import 'package:weather_flutter/ui/locations/locations_cubit.dart';
import 'package:weather_flutter/ui/search/search_cubit.dart';
import 'package:weather_flutter/ui/settings/location_access_cubit.dart';
import 'package:weather_flutter/ui/settings/settings_cubit.dart';

final GetIt getIt = GetIt.instance;

/// Preferences are awaited here so every later read is synchronous and the
/// first frame already carries the persisted theme and locale.
Future<void> configureDependencies() async {
  final preferences = await SharedPreferences.getInstance();

  getIt
    ..registerSingleton<SharedPreferences>(preferences)
    ..registerLazySingleton<ApiClient>(ApiClient.new)
    ..registerLazySingleton<WeatherRemoteDataSource>(
      () => OpenMeteoRemoteDataSource(api: getIt()),
    )
    ..registerLazySingleton<WeatherCacheLocalDataSource>(
      () => SharedPreferencesLocalDataSource(preferences: getIt()),
    )
    ..registerLazySingleton<WeatherRepository>(
      () => WeatherRepositoryImpl(remote: getIt(), cache: getIt()),
    )
    ..registerLazySingleton<SettingsLocalDataSource>(
      () => SharedPreferencesLocalDataSource(preferences: getIt()),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(local: getIt()),
    )
    ..registerLazySingleton<LocationsLocalDataSource>(
      () => SharedPreferencesLocalDataSource(preferences: getIt()),
    )
    ..registerLazySingleton<GeolocationDataSource>(GeolocatorDataSource.new)
    ..registerLazySingleton<LocationsRepository>(
      () => LocationsRepositoryImpl(local: getIt(), geolocation: getIt()),
    )
    ..registerFactory<SettingsCubit>(() => SettingsCubit(repository: getIt()))
    ..registerFactory<LocationsCubit>(
      () => LocationsCubit(locations: getIt(), weather: getIt()),
    )
    ..registerFactory<LocationAccessCubit>(
      () => LocationAccessCubit(locations: getIt()),
    )
    ..registerFactory<SearchCubit>(
      () => SearchCubit(weather: getIt(), locations: getIt()),
    )
    ..registerFactory<DetailCubit>(
      () => DetailCubit(weather: getIt(), locations: getIt()),
    );
}
