import 'package:cloud_firestore/cloud_firestore.dart';

class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.fullAddress,
    this.contactName,
    this.phone,
    this.landmark,
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String fullAddress;
  final String? contactName;
  final String? phone;
  final String? landmark;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  SavedAddress copyWith({
    String? id,
    String? label,
    String? fullAddress,
    String? contactName,
    String? phone,
    String? landmark,
    double? latitude,
    double? longitude,
    bool? isDefault,
  }) {
    return SavedAddress(
      id: id ?? this.id,
      label: label ?? this.label,
      fullAddress: fullAddress ?? this.fullAddress,
      contactName: contactName ?? this.contactName,
      phone: phone ?? this.phone,
      landmark: landmark ?? this.landmark,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  factory SavedAddress.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? const <String, dynamic>{};
    return SavedAddress(
      id: snapshot.id,
      label: (data['label'] as String?) ?? 'Other',
      fullAddress: (data['fullAddress'] as String?) ?? '',
      contactName: data['contactName'] as String?,
      phone: data['phone'] as String?,
      landmark: data['landmark'] as String?,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      isDefault: data['isDefault'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'label': label,
    'fullAddress': fullAddress,
    'contactName': contactName,
    'phone': normalizedPhone,
    'landmark': landmark,
    'latitude': latitude,
    'longitude': longitude,
    'isDefault': isDefault,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  String? get normalizedPhone {
    if (phone == null) return null;
    final digits = phone!.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    return phone!.startsWith('+') ? '+$digits' : digits;
  }

  bool get isValid {
    final cleanLabel = label.trim().toLowerCase();
    if (cleanLabel != 'home' && cleanLabel != 'work' && cleanLabel != 'other') {
      return false;
    }
    if (fullAddress.trim().isEmpty) return false;
    if (phone != null && phone!.trim().isNotEmpty) {
      final digits = phone!.replaceAll(RegExp(r'\D'), '');
      if (digits.length < 8) return false;
    }
    if (latitude != null && (latitude! < -90.0 || latitude! > 90.0)) {
      return false;
    }
    if (longitude != null && (longitude! < -180.0 || longitude! > 180.0)) {
      return false;
    }
    return true;
  }
}

