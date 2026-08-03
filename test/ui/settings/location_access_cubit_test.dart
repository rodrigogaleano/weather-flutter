import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_flutter/data/repositories/locations/locations_repository.dart';
import 'package:weather_flutter/domain/location/location_access.dart';
import 'package:weather_flutter/ui/settings/location_access_cubit.dart';

class _MockLocationsRepository extends Mock implements LocationsRepository {}

void main() {
  late _MockLocationsRepository locations;

  setUp(() {
    locations = _MockLocationsRepository();
    when(locations.requestLocationAccess).thenAnswer((_) async {});
    when(locations.openLocationSettings).thenAnswer((_) async {});
  });

  LocationAccessCubit build() => LocationAccessCubit(locations: locations);

  blocTest<LocationAccessCubit, LocationAccess>(
    'refresh reports what the platform answers',
    setUp: () => when(
      locations.locationAccess,
    ).thenAnswer((_) async => LocationAccess.granted),
    build: build,
    act: (cubit) => cubit.refresh(),
    expect: () => [LocationAccess.granted],
  );

  blocTest<LocationAccessCubit, LocationAccess>(
    'toggling on asks, then reads the answer back instead of assuming it',
    setUp: () {
      var asked = false;
      when(locations.requestLocationAccess).thenAnswer((_) async {
        asked = true;
      });
      when(locations.locationAccess).thenAnswer(
        (_) async => asked ? LocationAccess.granted : LocationAccess.denied,
      );
    },
    build: build,
    act: (cubit) async {
      await cubit.refresh();
      await cubit.toggle();
    },
    skip: 1,
    expect: () => [LocationAccess.granted],
    verify: (_) {
      verify(locations.requestLocationAccess).called(1);
      verifyNever(locations.openLocationSettings);
    },
  );

  blocTest<LocationAccessCubit, LocationAccess>(
    'toggling off goes straight to the settings, the only place that revokes',
    setUp: () => when(
      locations.locationAccess,
    ).thenAnswer((_) async => LocationAccess.granted),
    build: build,
    act: (cubit) async {
      await cubit.refresh();
      await cubit.toggle();
    },
    expect: () => [LocationAccess.granted],
    verify: (_) {
      verify(locations.openLocationSettings).called(1);
      verifyNever(locations.requestLocationAccess);
    },
  );

  blocTest<LocationAccessCubit, LocationAccess>(
    'a refusal that survives the request leaves the switch off',
    setUp: () => when(
      locations.locationAccess,
    ).thenAnswer((_) async => LocationAccess.denied),
    build: build,
    act: (cubit) => cubit.toggle(),
    expect: () => [LocationAccess.denied],
  );
}
