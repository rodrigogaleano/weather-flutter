import 'package:equatable/equatable.dart';

/// A spot on the globe with no name attached: what the device reports and what
/// the forecast is actually read by.
class Coordinates extends Equatable {
  const Coordinates({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}
