import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/catalog_item.dart';
import '../domain/category.dart';
import 'catalog_repository.dart';

/// Customer-facing, read-only catalog access.
///
/// Errors intentionally propagate through the stream so Riverpod can render a
/// real error state instead of silently showing stale or dummy data.
class FirestoreCatalogRepository implements CatalogRepository {
  FirestoreCatalogRepository([FirebaseFirestore? firestore])
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Stream<List<Category>> watchCategories() {
    return _firestore
        .collection('categories')
        .where('isActive', isEqualTo: true)
        .orderBy('sortOrder')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Category.fromMap(doc.id, doc.data()))
              .toList(growable: false),
        );
  }

  @override
  Stream<List<CatalogItem>> watchItems() {
    return _firestore
        .collection('items')
        .where('isActive', isEqualTo: true)
        .orderBy('sortOrder')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => CatalogItem.fromMap(doc.id, doc.data()))
              .toList(growable: false),
        );
  }
}
