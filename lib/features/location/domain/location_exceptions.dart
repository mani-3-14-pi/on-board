sealed class LocationException implements Exception {
  const LocationException(this.message);
  final String message;

  @override
  String toString() => message;
}

final class LocationServicesDisabledException extends LocationException {
  const LocationServicesDisabledException([
    super.message = 'Location services are disabled on your device.',
  ]);
}

final class LocationPermissionDeniedException extends LocationException {
  const LocationPermissionDeniedException([
    super.message = 'Location permission was denied.',
  ]);
}

final class LocationPermissionPermanentlyDeniedException
    extends LocationException {
  const LocationPermissionPermanentlyDeniedException([
    super.message =
        'Location permission is permanently denied. Please enable it in Settings.',
  ]);
}

final class LocationTimeoutException extends LocationException {
  const LocationTimeoutException([
    super.message = 'Unable to determine your location in time.',
  ]);
}

final class GeocodingException extends LocationException {
  const GeocodingException([
    super.message = 'Could not find a readable address for this location.',
  ]);
}
