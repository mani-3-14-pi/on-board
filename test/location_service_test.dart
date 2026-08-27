import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery/features/location/data/location_service.dart';
import 'package:food_delivery/features/location/domain/delivery_location.dart';
import 'package:food_delivery/features/location/domain/location_exceptions.dart';
import 'package:food_delivery/features/location/presentation/state/location_state.dart';
import 'package:geocoding/geocoding.dart';

void main() {
  group('formatPlacemark', () {
    test('returns "Set delivery location" when placemark is null', () {
      expect(formatPlacemark(null), 'Set delivery location');
    });

    test('returns "Set delivery location" when all placemark fields are empty', () {
      final placemark = Placemark(
        name: '',
        street: '',
        isoCountryCode: '',
        country: '',
        postalCode: '',
        administrativeArea: '',
        subAdministrativeArea: '',
        locality: '',
        subLocality: '',
        thoroughfare: '',
        subThoroughfare: '',
      );
      expect(formatPlacemark(placemark), 'Set delivery location');
    });

    test('formats subLocality and locality correctly', () {
      final placemark = Placemark(
        subLocality: 'Koramangala',
        locality: 'Bengaluru',
        administrativeArea: 'Karnataka',
        country: 'India',
      );
      expect(formatPlacemark(placemark), 'Koramangala, Bengaluru');
    });

    test('deduplicates identical locality and administrativeArea', () {
      final placemark = Placemark(
        subLocality: 'Downtown',
        locality: 'Austin',
        administrativeArea: 'Austin',
        country: 'USA',
      );
      expect(formatPlacemark(placemark), 'Downtown, Austin');
    });

    test('skips empty subLocality and uses locality and state', () {
      final placemark = Placemark(
        subLocality: '',
        locality: 'Indiranagar',
        administrativeArea: 'Bengaluru',
      );
      expect(formatPlacemark(placemark), 'Indiranagar, Bengaluru');
    });
  });

  group('DeliveryLocation model', () {
    test('instantiates with proper coordinates and displayName', () {
      const location = DeliveryLocation(
        latitude: 12.9352,
        longitude: 77.6245,
        displayName: 'Koramangala, Bengaluru',
        locality: 'Bengaluru',
      );

      expect(location.latitude, 12.9352);
      expect(location.longitude, 77.6245);
      expect(location.displayName, 'Koramangala, Bengaluru');
      expect(location.locality, 'Bengaluru');
    });
  });

  group('LocationState', () {
    test('initial state defaults', () {
      const state = LocationState();
      expect(state.status, LocationStatus.initial);
      expect(state.location, isNull);
      expect(state.isLoading, isFalse);
      expect(state.isReady, isFalse);
      expect(state.hasError, isFalse);
    });

    test('copyWith updates status and clears message', () {
      const state = LocationState(
        status: LocationStatus.failed,
        message: 'Some error',
      );
      final updated = state.copyWith(
        status: LocationStatus.loading,
        clearMessage: true,
      );
      expect(updated.status, LocationStatus.loading);
      expect(updated.message, isNull);
      expect(updated.isLoading, isTrue);
    });
  });

  group('LocationExceptions', () {
    test('verify typed exceptions', () {
      expect(
        const LocationServicesDisabledException().message,
        'Location services are disabled on your device.',
      );
      expect(
        const LocationPermissionDeniedException().message,
        'Location permission was denied.',
      );
      expect(
        const LocationPermissionPermanentlyDeniedException().message,
        contains('permanently denied'),
      );
      expect(
        const LocationTimeoutException().message,
        'Unable to determine your location in time.',
      );
    });
  });
}
