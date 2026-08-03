import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/domain/models/coordinates.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/ui/detail/detail_state.dart';
import 'package:weather_flutter/utils/result.dart';

class DetailCubit extends Cubit<DetailState> {
  DetailCubit({required this.weather, required this.locations})
    : super(const DetailState());

  final WeatherRepository weather;
  final LocationsRepository locations;

  Future<void> load(Coordinates coordinates) async {
    emit(
      state.copyWith(
        status: DetailStatus.loading,
        location: _named(coordinates),
      ),
    );

    final result = await weather.currentWeather(coordinates);
    if (isClosed) return;

    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: DetailStatus.success,
            weather: value.weather,
            isOffline: value.fromCache,
          ),
        );
      case Error(:final failure):
        emit(state.copyWith(status: DetailStatus.failure, failure: failure));
    }
  }

  Location? _named(Coordinates coordinates) {
    for (final location in locations.saved) {
      if (location.latitude == coordinates.latitude &&
          location.longitude == coordinates.longitude) {
        return location;
      }
    }
    return null;
  }
}
