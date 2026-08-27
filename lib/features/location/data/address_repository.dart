import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/saved_address.dart';

class AddressRepository {
  AddressRepository({required String userId, FirebaseFirestore? firestore})
    : _userId = userId,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final String _userId;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('users').doc(_userId).collection('addresses');

  Stream<List<SavedAddress>> watchAddresses() {
    return _collection.snapshots().map((snapshot) {
      final addresses = snapshot.docs
          .map(SavedAddress.fromSnapshot)
          .where((address) => address.fullAddress.trim().isNotEmpty)
          .toList();
      addresses.sort((a, b) {
        if (a.isDefault == b.isDefault) {
          return a.label.compareTo(b.label);
        }
        return a.isDefault ? -1 : 1;
      });
      return addresses;
    });
  }

  Future<String> saveAddress(SavedAddress address) async {
    if (!address.isValid) {
      throw ArgumentError('Invalid address data');
    }
    final document = address.id.isEmpty
        ? _collection.doc()
        : _collection.doc(address.id);
    if (address.isDefault) {
      await _firestore.runTransaction((transaction) async {
        await _clearDefaultExcept(transaction, document.id);
        transaction.set(document, address.toMap(), SetOptions(merge: true));
      });
    } else {
      await document.set(address.toMap(), SetOptions(merge: true));
    }
    return document.id;
  }

  Future<void> setDefault(String addressId) async {
    await _firestore.runTransaction((transaction) async {
      await _clearDefaultExcept(transaction, addressId);
      transaction.update(_collection.doc(addressId), {
        'isDefault': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> deleteAddress(String addressId) =>
      _collection.doc(addressId).delete();

  Future<void> _clearDefaultExcept(Transaction transaction, String addressId) async {
    final snapshot = await _collection.where('isDefault', isEqualTo: true).get();
    for (final doc in snapshot.docs) {
      if (doc.id != addressId) {
        transaction.update(doc.reference, {
          'isDefault': false,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    }
  }

}
