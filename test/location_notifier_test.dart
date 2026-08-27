import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:food_delivery/features/location/data/location_service.dart';
import 'package:food_delivery/features/location/domain/delivery_location.dart';
import 'package:food_delivery/features/location/domain/location_exceptions.dart';
import 'package:food_delivery/features/location/domain/saved_address.dart';
import 'package:food_delivery/features/location/presentation/providers/address_providers.dart';
import 'package:food_delivery/features/location/presentation/providers/location_providers.dart';
import 'package:food_delivery/features/location/presentation/state/location_state.dart';

class MockLocationService implements LocationService {
  MockLocationService({
    this.locationResult,
    this.serviceEnabled = true,
    this.checkPermissionResult = LocationPermission.whileInUse,
    this.requestPermissionResult = LocationPermission.whileInUse,
    this.exceptionToThrow,
  });

  final DeliveryLocation? locationResult;
  final bool serviceEnabled;
  final LocationPermission checkPermissionResult;
  final LocationPermission requestPermissionResult;
  final Object? exceptionToThrow;

  @override
  Future<DeliveryLocation> getCurrentDeliveryLocation() async {
    if (exceptionToThrow != null) {
      throw exceptionToThrow!;
    }
    if (!serviceEnabled) {
      throw const LocationServicesDisabledException();
    }
    if (checkPermissionResult == LocationPermission.denied &&
        requestPermissionResult == LocationPermission.denied) {
      throw const LocationPermissionDeniedException();
    }
    if (checkPermissionResult == LocationPermission.deniedForever ||
        requestPermissionResult == LocationPermission.deniedForever) {
      throw const LocationPermissionPermanentlyDeniedException();
    }
    return locationResult ?? const DeliveryLocation(
      latitude: 12.34,
      longitude: 56.78,
      displayName: 'Mock Location',
    );
  }

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async => checkPermissionResult;

  @override
  Future<LocationPermission> requestPermission() async => requestPermissionResult;

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}

void main() {
  ProviderContainer createContainer({
    required LocationService locationService,
    List<SavedAddress> savedAddresses = const [],
  }) {
    return ProviderContainer(
      overrides: [
        locationServiceProvider.overrideWithValue(locationService),
        savedAddressesProvider.overrideWith((ref) => Stream.value(savedAddresses)),
      ],
    );
  }

  group('LocationNotifier state machine tests', () {
    test('Successful GPS lookup updates state to ready', () async {
      final mockService = MockLocationService(
        locationResult: const DeliveryLocation(
          latitude: 10.0,
          longitude: 20.0,
          displayName: 'Test Street, City',
        ),
      );

      final container = createContainer(locationService: mockService);
      addTearDown(container.dispose);

      final notifier = container.read(locationNotifierProvider.notifier);

      expect(container.read(locationNotifierProvider).status, LocationStatus.initial);

      await notifier.loadCurrentLocation();

      final state = container.read(locationNotifierProvider);
      expect(state.status, LocationStatus.ready);
      expect(state.location?.latitude, 10.0);
      expect(state.location?.longitude, 20.0);
      expect(state.location?.displayName, 'Test Street, City');
    });

    test('LocationServicesDisabledException sets servicesDisabled status', () async {
      final mockService = MockLocationService(
        exceptionToThrow: const LocationServicesDisabledException(),
      );

      final container = createContainer(locationService: mockService);
      addTearDown(container.dispose);

      final notifier = container.read(locationNotifierProvider.notifier);
      await notifier.loadCurrentLocation();

      final state = container.read(locationNotifierProvider);
      expect(state.status, LocationStatus.servicesDisabled);
      expect(state.message, contains('Turn on location services'));
    });

    test('LocationPermissionDeniedException sets permissionDenied status', () async {
      final mockService = MockLocationService(
        exceptionToThrow: const LocationPermissionDeniedException(),
      );

      final container = createContainer(locationService: mockService);
      addTearDown(container.dispose);

      final notifier = container.read(locationNotifierProvider.notifier);
      await notifier.loadCurrentLocation();

      final state = container.read(locationNotifierProvider);
      expect(state.status, LocationStatus.permissionDenied);
      expect(state.message, contains('Allow location'));
    });

    test('LocationPermissionPermanentlyDeniedException sets permissionPermanentlyDenied status', () async {
      final mockService = MockLocationService(
        exceptionToThrow: const LocationPermissionPermanentlyDeniedException(),
      );

      final container = createContainer(locationService: mockService);
      addTearDown(container.dispose);

      final notifier = container.read(locationNotifierProvider.notifier);
      await notifier.loadCurrentLocation();

      final state = container.read(locationNotifierProvider);
      expect(state.status, LocationStatus.permissionPermanentlyDenied);
      expect(state.message, contains('Location permission is off'));
    });

    test('LocationTimeoutException sets failed status', () async {
      final mockService = MockLocationService(
        exceptionToThrow: const LocationTimeoutException(),
      );

      final container = createContainer(locationService: mockService);
      addTearDown(container.dispose);

      final notifier = container.read(locationNotifierProvider.notifier);
      await notifier.loadCurrentLocation();

      final state = container.read(locationNotifierProvider);
      expect(state.status, LocationStatus.failed);
      expect(state.message, contains('We could not find your location'));
    });

    test('Auto-loads default saved address on initialization/stream updates', () async {
      final mockService = MockLocationService();

      final savedAddress = const SavedAddress(
        id: 'addr_abc',
        label: 'Home',
        fullAddress: '789 Default St',
        isDefault: true,
      );

      final container = createContainer(
        locationService: mockService,
        savedAddresses: [savedAddress],
      );
      addTearDown(container.dispose);

      // Listen to the provider to keep it active and propagate changes
      final subscription = container.listen(locationNotifierProvider, (_, __) {});
      addTearDown(subscription.close);

      // Allow the microtask queue to process stream updates
      await pumpEventQueue();

      final state = container.read(locationNotifierProvider);
      expect(state.savedAddress?.id, 'addr_abc');
      expect(state.savedAddress?.fullAddress, '789 Default St');
    });
  });
}
