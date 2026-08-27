import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery/features/location/domain/saved_address.dart';

// ignore: subtype_of_sealed_class
class FakeDocumentSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  FakeDocumentSnapshot(this.id, this._data);

  @override
  final String id;
  final Map<String, dynamic>? _data;

  @override
  Map<String, dynamic>? data() => _data;

  @override
  bool get exists => _data != null;

  @override
  dynamic operator [](Object key) => _data?[key];

  @override
  dynamic get(Object key) => _data?[key];

  @override
  SnapshotMetadata get metadata => throw UnimplementedError();

  @override
  DocumentReference<Map<String, dynamic>> get reference => throw UnimplementedError();
}

void main() {
  group('SavedAddress validation tests', () {
    test('Valid home address validation', () {
      const address = SavedAddress(
        id: '123',
        label: 'Home',
        fullAddress: '123 Main St',
        latitude: 12.345,
        longitude: 67.890,
      );
      expect(address.isValid, isTrue);
    });

    test('Invalid label validation', () {
      const address = SavedAddress(
        id: '123',
        label: 'Gym', // Not one of Home, Work, Other
        fullAddress: '123 Main St',
      );
      expect(address.isValid, isFalse);
    });

    test('Empty address validation', () {
      const address = SavedAddress(
        id: '123',
        label: 'Home',
        fullAddress: '',
      );
      expect(address.isValid, isFalse);
    });

    test('Valid phone validation', () {
      const address = SavedAddress(
        id: '123',
        label: 'Work',
        fullAddress: '123 Main St',
        phone: '+1 555-0199',
      );
      expect(address.isValid, isTrue);
    });

    test('Invalid short phone validation', () {
      const address = SavedAddress(
        id: '123',
        label: 'Work',
        fullAddress: '123 Main St',
        phone: '123',
      );
      expect(address.isValid, isFalse);
    });

    test('Invalid coordinates validation', () {
      const address = SavedAddress(
        id: '123',
        label: 'Other',
        fullAddress: '123 Main St',
        latitude: 95.0, // Invalid latitude (> 90)
        longitude: 12.0,
      );
      expect(address.isValid, isFalse);
    });
  });

  group('SavedAddress serialization tests', () {
    test('toMap uses normalized phone', () {
      const address = SavedAddress(
        id: '123',
        label: 'Home',
        fullAddress: '123 Main St',
        phone: '+1 (555) 123-4567',
      );
      final map = address.toMap();
      expect(map['phone'], '+15551234567');
    });

    test('fromSnapshot parses fields correctly', () {
      final snapshot = FakeDocumentSnapshot('abc', {
        'label': 'Work',
        'fullAddress': '456 Business Rd',
        'phone': '987654321',
        'latitude': -12.34,
        'longitude': 56.78,
        'isDefault': true,
      });

      final address = SavedAddress.fromSnapshot(snapshot);
      expect(address.id, 'abc');
      expect(address.label, 'Work');
      expect(address.fullAddress, '456 Business Rd');
      expect(address.phone, '987654321');
      expect(address.latitude, -12.34);
      expect(address.longitude, 56.78);
      expect(address.isDefault, isTrue);
    });
  });
}
