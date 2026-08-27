import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/delivery_location.dart';
import '../domain/location_exceptions.dart';

String formatPlacemark(Placemark? place) {
  if (place == null) return 'Set delivery location';

  final values = <String>[
    place.subLocality ?? '',
    place.locality ?? '',
    place.administrativeArea ?? '',
    place.country ?? '',
  ].map((value) => value.trim()).where((value) => value.isNotEmpty).toList();

  final uniqueValues = <String>[];
  for (final value in values) {
    if (!uniqueValues.any(
      (item) => item.toLowerCase() == value.toLowerCase(),
    )) {
      uniqueValues.add(value);
    }
  }

  if (uniqueValues.isEmpty) {
    return 'Set delivery location';
  }

  // Return up to 2 distinct components (e.g., "Koramangala, Bengaluru")
  return uniqueValues.take(2).join(', ');
}

abstract interface class LocationService {
  Future<DeliveryLocation> getCurrentDeliveryLocation();
  Future<bool> isLocationServiceEnabled();
  Future<LocationPermission> checkPermission();
  Future<LocationPermission> requestPermission();
  Future<bool> openLocationSettings();
  Future<bool> openAppSettings();
}

class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<bool> isLocationServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();

  @override
  Future<LocationPermission> checkPermission() => Geolocator.checkPermission();

  @override
  Future<LocationPermission> requestPermission() =>
      Geolocator.requestPermission();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<DeliveryLocation> getCurrentDeliveryLocation() async {
    final serviceEnabled = await isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServicesDisabledException();
    }

    var permission = await checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationPermissionDeniedException();
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionPermanentlyDeniedException();
    }

    Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } on TimeoutException {
      throw const LocationTimeoutException();
    } catch (e) {
      debugPrint('[LocationService] getCurrentPosition error: $e');
      throw const LocationTimeoutException();
    }

    Placemark? place;
    try {
      final geocoding = Geocoding();
      final placemarks = await geocoding.placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      place = placemarks.firstOrNull;
    } catch (e) {
      debugPrint('[LocationService] placemarkFromCoordinates error: $e');
      // Even if geocoding fails, fallback gracefully or use coords
    }

    final displayName = formatPlacemark(place);

    return DeliveryLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      displayName: displayName,
      locality: place?.locality,
      subLocality: place?.subLocality,
      city: place?.locality,
      administrativeArea: place?.administrativeArea,
      postalCode: place?.postalCode,
    );
  }
}
