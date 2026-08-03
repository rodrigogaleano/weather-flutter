import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_flutter/data/data_sources/geolocation_data_source.dart';
import 'package:weather_flutter/data/data_sources/shared_preferences_local_data_source.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository_impl.dart';
import 'package:weather_flutter/domain/location/location_access.dart';
import 'package:weather_flutter/domain/location/location_failure.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/utils/result.dart';

import '../../../support/result_helpers.dart';
import '../../../support/weather_fixtures.dart';

class _MockGeolocationDataSource extends Mock
    implements GeolocationDataSource {}

Future<LocationsRepositoryImpl> _repositoryWith(
  Object? stored, {
  GeolocationDataSource? geolocation,
}) async {
  SharedPreferences.setMockInitialValues(
    stored == null ? {} : {'flutter.locations.saved': stored},
  );
  final preferences = await SharedPreferences.getInstance();
  return LocationsRepositoryImpl(
    local: SharedPreferencesLocalDataSource(preferences: preferences),
    geolocation: geolocation ?? _MockGeolocationDataSource(),
  );
}

void main() {
  test('saved is empty before anything is stored', () async {
    final repository = await _repositoryWith(null);

    expect(repository.saved, isEmpty);
  });

  test('save round-trips through the store', () async {
    final repository = await _repositoryWith(null);

    await repository.save(tokyo);

    expect(repository.saved, [tokyo]);
  });

  test('save keeps the order places were added in', () async {
    final repository = await _repositoryWith(null);

    await repository.save(tokyo);
    await repository.save(delhi);

    expect(repository.saved, [tokyo, delhi]);
  });

  test('save ignores a place already stored at the same coordinates', () async {
    final repository = await _repositoryWith(null);
    final renamed = Location(
      name: 'Tōkyō',
      latitude: tokyo.latitude,
      longitude: tokyo.longitude,
    );

    await repository.save(tokyo);
    await repository.save(renamed);

    expect(repository.saved, [tokyo]);
  });

  test('remove drops only the matching place', () async {
    final repository = await _repositoryWith(null);

    await repository.save(tokyo);
    await repository.save(delhi);
    await repository.remove(tokyo);

    expect(repository.saved, [delhi]);
  });

  test('remove is a no-op for a place that was never saved', () async {
    final repository = await _repositoryWith(null);

    await repository.save(tokyo);
    await repository.remove(delhi);

    expect(repository.saved, [tokyo]);
  });

  test('a malformed store reads as empty rather than throwing', () async {
    final repository = await _repositoryWith('[{"name":"Tokyo"}]');

    expect(repository.saved, isEmpty);
  });

  test('a store that is not even JSON reads as empty', () async {
    final repository = await _repositoryWith('not json');

    expect(repository.saved, isEmpty);
  });

  test('saving over a malformed store replaces it', () async {
    final repository = await _repositoryWith('not json');

    await repository.save(tokyo);

    expect(repository.saved, [tokyo]);
  });

  group('currentPosition', () {
    test('hands the sensor reading over untouched', () async {
      final geolocation = _MockGeolocationDataSource();
      when(
        geolocation.currentPosition,
      ).thenAnswer((_) async => const Result.ok(here));
      final repository = await _repositoryWith(null, geolocation: geolocation);

      expect(okValue(await repository.currentPosition()), here);
    });

    test('passes the failure through untouched', () async {
      final geolocation = _MockGeolocationDataSource();
      when(geolocation.currentPosition).thenAnswer(
        (_) async => const Result.error(LocationFailure.permissionDenied),
      );
      final repository = await _repositoryWith(null, geolocation: geolocation);

      expect(
        errorFailure(await repository.currentPosition()),
        LocationFailure.permissionDenied,
      );
    });
  });

  group('location access', () {
    test('reports what the sensor says', () async {
      final geolocation = _MockGeolocationDataSource();
      when(geolocation.access).thenAnswer((_) async => LocationAccess.denied);
      final repository = await _repositoryWith(null, geolocation: geolocation);

      expect(await repository.locationAccess(), LocationAccess.denied);
    });

    test('forwards the request to the sensor', () async {
      final geolocation = _MockGeolocationDataSource();
      when(geolocation.requestAccess).thenAnswer((_) async {});
      final repository = await _repositoryWith(null, geolocation: geolocation);

      await repository.requestLocationAccess();

      verify(geolocation.requestAccess).called(1);
    });

    test('forwards the settings detour to the sensor', () async {
      final geolocation = _MockGeolocationDataSource();
      when(geolocation.openSettings).thenAnswer((_) async {});
      final repository = await _repositoryWith(null, geolocation: geolocation);

      await repository.openLocationSettings();

      verify(geolocation.openSettings).called(1);
    });
  });
}
