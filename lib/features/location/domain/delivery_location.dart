class DeliveryLocation {
  const DeliveryLocation({
    required this.latitude,
    required this.longitude,
    required this.displayName,
    this.locality,
    this.subLocality,
    this.city,
    this.administrativeArea,
    this.postalCode,
  });

  final double latitude;
  final double longitude;
  final String displayName;
  final String? locality;
  final String? subLocality;
  final String? city;
  final String? administrativeArea;
  final String? postalCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeliveryLocation &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          displayName == other.displayName;

  @override
  int get hashCode =>
      latitude.hashCode ^ longitude.hashCode ^ displayName.hashCode;

  @override
  String toString() =>
      'DeliveryLocation($displayName, lat: $latitude, lng: $longitude)';
}
