import '../../domain/delivery_location.dart';

import '../../domain/saved_address.dart';

enum LocationStatus {
  initial,
  explaining,
  loading,
  ready,
  servicesDisabled,
  permissionDenied,
  permissionPermanentlyDenied,
  failed,
}

class LocationState {
  const LocationState({
    this.status = LocationStatus.initial,
    this.location,
    this.savedAddress,
    this.message,
  });

  final LocationStatus status;
  final DeliveryLocation? location;
  final SavedAddress? savedAddress;
  final String? message;

  bool get isLoading => status == LocationStatus.loading;
  bool get isReady => status == LocationStatus.ready;
  bool get hasError =>
      status == LocationStatus.servicesDisabled ||
      status == LocationStatus.permissionDenied ||
      status == LocationStatus.permissionPermanentlyDenied ||
      status == LocationStatus.failed;

  LocationState copyWith({
    LocationStatus? status,
    DeliveryLocation? location,
    SavedAddress? savedAddress,
    String? message,
    bool clearLocation = false,
    bool clearSavedAddress = false,
    bool clearMessage = false,
  }) {
    return LocationState(
      status: status ?? this.status,
      location: clearLocation ? null : (location ?? this.location),
      savedAddress: clearSavedAddress ? null : (savedAddress ?? this.savedAddress),
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          location == other.location &&
          savedAddress == other.savedAddress &&
          message == other.message;

  @override
  int get hashCode =>
      status.hashCode ^
      location.hashCode ^
      savedAddress.hashCode ^
      message.hashCode;

  @override
  String toString() =>
      'LocationState(status: $status, location: ${location?.displayName}, savedAddress: ${savedAddress?.label}, message: $message)';
}
