import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository.dart';
import 'package:weather_flutter/domain/location/location_access.dart';

/// The state is the enum itself: there is one datum, and its values are
/// disjoint. Kept off `SettingsState`, which hydrates before the first frame
/// and has nothing to await.
class LocationAccessCubit extends Cubit<LocationAccess> {
  LocationAccessCubit({required this.locations})
    : super(LocationAccess.unknown);

  final LocationsRepository locations;

  Future<void> refresh() async => emit(await locations.locationAccess());

  /// Both directions end at the system settings, because the app can ask for
  /// the permission but never take it back.
  Future<void> toggle() async {
    if (state == LocationAccess.granted) {
      await locations.openLocationSettings();
    } else {
      await locations.requestLocationAccess();
    }
    await refresh();
  }
}
