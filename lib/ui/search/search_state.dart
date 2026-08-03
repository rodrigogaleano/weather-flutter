import 'package:equatable/equatable.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/domain/weather/weather_failure.dart';

/// A sealed hierarchy rather than the status enum the other features use: the
/// screen's states are disjoint and nothing survives the transition between
/// them, so there is no shared data for one class to hold.
sealed class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

/// Nothing to search for yet: the field is empty or still too short.
final class SearchInitial extends SearchState {
  const SearchInitial();
}

final class SearchResults extends SearchState {
  const SearchResults(this.locations);

  final List<Location> locations;

  @override
  List<Object?> get props => [locations];
}

/// A query the geocoder matched nothing for. It carries the query because the
/// message quotes it back.
final class SearchNoMatches extends SearchState {
  const SearchNoMatches(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// The mockup draws no error for the search, so it borrows the no matches
/// shape and adds a retry. It carries the query for that retry to repeat.
final class SearchFailure extends SearchState {
  const SearchFailure(this.query, this.failure);

  final String query;
  final WeatherFailure failure;

  @override
  List<Object?> get props => [query, failure];
}
