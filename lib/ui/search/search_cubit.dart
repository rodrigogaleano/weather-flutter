import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository.dart';
import 'package:weather_flutter/data/repositories/weather/weather_repository.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/ui/search/search_state.dart';
import 'package:weather_flutter/utils/result.dart';

const Duration _debounce = Duration(milliseconds: 300);

/// A single letter matches half the planet, so the geocoder is only worth
/// asking from the second one on.
const int _minimumQueryLength = 2;

class SearchCubit extends Cubit<SearchState> {
  SearchCubit({required this.weather, required this.locations})
    : super(const SearchInitial());

  final WeatherRepository weather;
  final LocationsRepository locations;

  Timer? _pending;

  /// [language] comes from the screen: this Cubit is built by a factory that
  /// knows nothing about the locale, and the geocoder returns city names in
  /// whichever one it is given.
  void search(String query, {required String language}) {
    _pending?.cancel();

    final trimmed = query.trim();
    if (trimmed.length < _minimumQueryLength) {
      emit(const SearchInitial());
      return;
    }

    _pending = Timer(_debounce, () => _run(trimmed, language));
  }

  Future<void> save(Location location) => locations.save(location);

  Future<void> _run(String query, String language) async {
    final result = await weather.searchLocations(query, language: language);
    if (isClosed) return;

    switch (result) {
      case Ok(:final value):
        // An empty list is an answer, not a failure: the city simply does not
        // exist under that spelling.
        emit(value.isEmpty ? SearchNoMatches(query) : SearchResults(value));
      case Error(:final failure):
        emit(SearchFailure(query, failure));
    }
  }

  @override
  Future<void> close() {
    _pending?.cancel();
    return super.close();
  }
}
