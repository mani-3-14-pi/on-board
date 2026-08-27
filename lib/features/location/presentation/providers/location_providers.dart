import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/location_service.dart';
import '../../domain/location_exceptions.dart';
import '../../domain/saved_address.dart';
import 'address_providers.dart';
import '../state/location_state.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return const GeolocatorLocationService();
});

class LocationNotifier extends Notifier<LocationState> {
  @override
  LocationState build() {
    // Listen to authentication changes to clear address/location on logout
    ref.listen<AsyncValue<dynamic>>(authStateProvider, (previous, next) {
      next.whenData((user) {
        if (user == null) {
          clear();
        }
      });
    });

    // Listen to address book updates to sync the selected/default address
    ref.listen<AsyncValue<List<SavedAddress>>>(savedAddressesProvider, (previous, next) {
      next.whenData((addresses) {
        _syncSavedAddresses(addresses);
      });
    });

    // Initialize with default address if already loaded
    final addressesAsync = ref.read(savedAddressesProvider);
    SavedAddress? initialDefault;
    addressesAsync.whenData((addresses) {
      final defaultList = addresses.where((a) => a.isDefault).toList();
      if (defaultList.isNotEmpty) {
        initialDefault = defaultList.first;
      }
    });

    return LocationState(savedAddress: initialDefault);
  }

  void _syncSavedAddresses(List<SavedAddress> addresses) {
    if (state.savedAddress == null) {
      final defaultAddressList = addresses.where((a) => a.isDefault).toList();
      if (defaultAddressList.isNotEmpty) {
        state = state.copyWith(savedAddress: defaultAddressList.first);
      }
    } else {
      final current = state.savedAddress!;
      final foundList = addresses.where((a) => a.id == current.id).toList();
      if (foundList.isEmpty) {
        final defaultAddressList = addresses.where((a) => a.isDefault).toList();
        if (defaultAddressList.isNotEmpty) {
          state = state.copyWith(savedAddress: defaultAddressList.first);
        } else {
          state = state.copyWith(clearSavedAddress: true);
        }
      } else {
        state = state.copyWith(savedAddress: foundList.first);
      }
    }
  }

  void setExplaining() {
    state = state.copyWith(status: LocationStatus.explaining);
  }

  Future<void> loadCurrentLocation() async {
    if (state.isLoading) return;

    state = state.copyWith(status: LocationStatus.loading, clearMessage: true);

    try {
      final service = ref.read(locationServiceProvider);
      final location = await service.getCurrentDeliveryLocation();

      state = state.copyWith(
        status: LocationStatus.ready,
        location: location,
        clearMessage: true,
      );
    } on LocationServicesDisabledException {
      state = state.copyWith(
        status: LocationStatus.servicesDisabled,
        message: 'Turn on location services',
      );
    } on LocationPermissionDeniedException {
      state = state.copyWith(
        status: LocationStatus.permissionDenied,
        message: 'Allow location to see nearby restaurants',
      );
    } on LocationPermissionPermanentlyDeniedException {
      state = state.copyWith(
        status: LocationStatus.permissionPermanentlyDenied,
        message: 'Location permission is off',
      );
    } on LocationTimeoutException {
      state = state.copyWith(
        status: LocationStatus.failed,
        message: 'We could not find your location',
      );
    } catch (e) {
      debugPrint('[LocationNotifier] Unexpected error: $e');
      state = state.copyWith(
        status: LocationStatus.failed,
        message: 'Location unavailable',
      );
    }
  }

  Future<void> retry() async {
    await loadCurrentLocation();
  }

  void selectSavedAddress(SavedAddress address) {
    state = state.copyWith(savedAddress: address, clearMessage: true);
  }

  Future<String?> saveCurrentLocation({
    required String label,
    String? contactName,
    String? phone,
    String? landmark,
  }) async {
    final location = state.location;
    if (location == null) return null;
    final address = SavedAddress(
      id: '',
      label: label,
      fullAddress: location.displayName,
      contactName: contactName,
      phone: phone,
      landmark: landmark,
      latitude: location.latitude,
      longitude: location.longitude,
      isDefault: true,
    );
    final id = await ref.read(addressActionsProvider).save(address);
    if (id != null) {
      state = state.copyWith(savedAddress: address.copyWith(id: id));
    }
    return id;
  }

  Future<bool> openLocationSettings() async {
    final service = ref.read(locationServiceProvider);
    return service.openLocationSettings();
  }

  Future<bool> openAppSettings() async {
    final service = ref.read(locationServiceProvider);
    return service.openAppSettings();
  }

  void clear() {
    state = const LocationState();
  }
}

final locationNotifierProvider =
    NotifierProvider<LocationNotifier, LocationState>(LocationNotifier.new);
