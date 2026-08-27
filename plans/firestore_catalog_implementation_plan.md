# MealMate — Firestore Catalog Implementation Plan

## Objective

Replace the current mock catalog data with a real Cloud Firestore catalog. The app must read categories and food/restaurant records through live Firestore streams, expose those streams through Riverpod, render Browse and Categories from the stream state, and protect the database with authentication-based security rules.

The first Firestore milestone is read-only catalog data. Customers can browse and filter the catalog, but the mobile client must not be allowed to create or modify restaurant catalog records.

Cloud Firestore snapshot listeners provide an initial snapshot and then deliver later changes, which makes them suitable for the live Browse and Categories requirements.[1]

---

## 1. Scope and delivery order

Implement the work in this order:

```text
1. Create Firestore database
2. Create categories and items collections
3. Add seed data
4. Add Firestore security rules
5. Add Dart models
6. Add repositories
7. Add Riverpod stream providers
8. Connect Browse to live data
9. Connect All Categories to live data
10. Add search and category filtering
11. Add loading, empty, and error states
12. Add tests and verify the real device flow
```

Do not begin with orders, payments, restaurant administration, or an admin write interface. Those are separate future features.

---

## 2. Firebase Console setup

### 2.1 Create Firestore

In Firebase Console, open the MealMate project and navigate to:

```text
Firestore Database
→ Create database
```

Use a region close to the expected users. The Firestore location cannot be changed easily later, so choose deliberately.

Use test mode only for the shortest possible development period. The final implementation must publish authentication-based rules. Firebase recommends using Authentication with Cloud Firestore Security Rules for user-based access control.[2]

### 2.2 Enable the Flutter package

The project should include:

```yaml
cloud_firestore: ^6.9.0
```

Run:

```bash
flutter pub get
```

Firebase Core and Firebase Authentication must already be initialized before a Firestore repository is used.

---

## 3. Firestore collections

Use three top-level collections:

```text
categories
items
users
```

The first two are catalog collections. The `users` collection is created or updated after a real Firebase login.

### 3.1 `categories` collection

Document ID should be a stable slug rather than a random ID. Stable IDs make category filtering predictable.

Example:

```text
categories/pizza
```

Required fields:

| Field | Type | Example | Purpose |
|---|---|---|---|
| `name` | string | `Pizza` | Display name |
| `imageUrl` | string | `https://...` | Category artwork |
| `itemCount` | number | `24` | Display count |
| `sortOrder` | number | `1` | Stable display order |
| `isActive` | boolean | `true` | Hide inactive categories |
| `createdAt` | timestamp | server timestamp | Audit field |
| `updatedAt` | timestamp | server timestamp | Audit field |

Recommended seed categories:

```text
pizza
burgers
indian
asian
healthy
desserts
```

### 3.2 `items` collection

The `items` collection represents restaurant cards or food offers shown by Browse. Keep the first version flat so it is easy to query.

Example:

```text
items/item_001
```

Required fields:

| Field | Type | Example | Purpose |
|---|---|---|---|
| `title` | string | `Margherita Pizza` | Card title |
| `categoryId` | string | `pizza` | Category filter key |
| `imageUrl` | string | `https://...` | Food or restaurant image |
| `price` | number | `299` | Price in local currency |
| `rating` | number | `4.7` | Customer rating |
| `restaurant` | string | `Roma Kitchen` | Restaurant name |
| `cuisine` | string | `Italian` | Supporting text |
| `deliveryMin` | number | `25` | Lower delivery estimate |
| `deliveryMax` | number | `35` | Upper delivery estimate |
| `deliveryFee` | number | `39` | Delivery fee |
| `badge` | string or null | `Popular` | Optional card badge |
| `isActive` | boolean | `true` | Hide unavailable records |
| `sortOrder` | number | `1` | Stable ordering |
| `createdAt` | timestamp | server timestamp | Audit field |
| `updatedAt` | timestamp | server timestamp | Audit field |

Seed at least ten records distributed across all six categories. Use realistic names, prices, ratings, delivery times, and restaurant names.

### 3.3 `users` collection

The user document ID must equal the Firebase Authentication UID:

```text
users/{firebaseAuthUid}
```

Required initial fields:

| Field | Type | Purpose |
|---|---|---|
| `phone` | string | Authenticated phone number |
| `fcmToken` | string or null | Push notification token |
| `createdAt` | timestamp | First profile creation |
| `updatedAt` | timestamp | Last profile update |
| `displayName` | string or null | Future profile name |
| `savedAddress` | map or null | Future delivery address |

Do not use the phone number as the document ID. Firebase UID is safer and remains stable for the authenticated account.

---

## 4. Seed data

### 4.1 Manual seed option

For the first milestone, manually add documents in Firebase Console. This is acceptable for ten to twenty records and makes the data easy to inspect.

### 4.2 Scripted seed option

For repeatable setup, create a development-only seed script. Never ship service-account credentials inside the Flutter app.

Preferred options are:

- Use the Firebase Console for the initial assignment seed.
- Use a secure server-side script with the Firebase Admin SDK.
- Use the Firebase Emulator for local development.

Never put a service-account JSON file under `lib/`, `assets/`, or the mobile APK.

### 4.3 Seed-data quality checklist

- [ ] Every `categoryId` used by an item exists in `categories`.
- [ ] Every category has a non-empty name.
- [ ] Every active item has a valid title.
- [ ] Prices are stored as numbers, not formatted strings.
- [ ] Ratings are stored as numbers.
- [ ] Delivery times are stored as numbers.
- [ ] `isActive` is present on every catalog record.
- [ ] Image URLs have a placeholder fallback.
- [ ] `sortOrder` is present for stable output.
- [ ] Timestamps use Firestore timestamps.

---

## 5. Firestore queries

### Categories query

The repository should read active categories in order:

```dart
FirebaseFirestore.instance
    .collection('categories')
    .where('isActive', isEqualTo: true)
    .orderBy('sortOrder')
    .snapshots();
```

### Items query

The repository should read active items in order:

```dart
FirebaseFirestore.instance
    .collection('items')
    .where('isActive', isEqualTo: true)
    .orderBy('sortOrder')
    .snapshots();
```

Firestore automatically provides many single-field indexes, while more complex combinations may require a composite index.[3] If Firestore displays a missing-index error, use the generated Firebase Console link to create the index rather than guessing its definition.

For the first version, download the active catalog stream once and apply search/category filtering in Dart. This avoids unnecessary composite queries and keeps the interaction fast for a small assignment dataset.

---

## 6. Dart models

Create immutable models with defensive converters.

### Category model

```dart
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.itemCount,
    required this.sortOrder,
    required this.isActive,
  });

  final String id;
  final String name;
  final String imageUrl;
  final int itemCount;
  final int sortOrder;
  final bool isActive;

  factory Category.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? <String, dynamic>{};
    return Category(
      id: snapshot.id,
      name: data['name'] as String? ?? 'Unnamed category',
      imageUrl: data['imageUrl'] as String? ?? '',
      itemCount: (data['itemCount'] as num?)?.toInt() ?? 0,
      sortOrder: (data['sortOrder'] as num?)?.toInt() ?? 0,
      isActive: data['isActive'] as bool? ?? false,
    );
  }
}
```

### Catalog item model

```dart
class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.imageUrl,
    required this.price,
    required this.rating,
    required this.restaurant,
    required this.cuisine,
    required this.deliveryMin,
    required this.deliveryMax,
    required this.deliveryFee,
    required this.isActive,
    this.badge,
  });

  final String id;
  final String title;
  final String categoryId;
  final String imageUrl;
  final double price;
  final double rating;
  final String restaurant;
  final String cuisine;
  final int deliveryMin;
  final int deliveryMax;
  final double deliveryFee;
  final bool isActive;
  final String? badge;

  factory CatalogItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? <String, dynamic>{};
    return CatalogItem(
      id: snapshot.id,
      title: data['title'] as String? ?? 'Unnamed item',
      categoryId: data['categoryId'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      restaurant: data['restaurant'] as String? ?? 'Local restaurant',
      cuisine: data['cuisine'] as String? ?? '',
      deliveryMin: (data['deliveryMin'] as num?)?.toInt() ?? 0,
      deliveryMax: (data['deliveryMax'] as num?)?.toInt() ?? 0,
      deliveryFee: (data['deliveryFee'] as num?)?.toDouble() ?? 0,
      isActive: data['isActive'] as bool? ?? false,
      badge: data['badge'] as String?,
    );
  }
}
```

Do not let a malformed document crash the entire stream. The converter should use safe defaults or report a recoverable parsing error.

---

## 7. Repository layer

Create interfaces first:

```dart
abstract interface class CatalogRepository {
  Stream<List<Category>> watchCategories();
  Stream<List<CatalogItem>> watchItems();
}
```

Implement them with Firestore:

```dart
class FirestoreCatalogRepository implements CatalogRepository {
  FirestoreCatalogRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<List<Category>> watchCategories() {
    return _firestore
        .collection('categories')
        .where('isActive', isEqualTo: true)
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map(Category.fromFirestore).toList();
        });
  }

  @override
  Stream<List<CatalogItem>> watchItems() {
    return _firestore
        .collection('items')
        .where('isActive', isEqualTo: true)
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map(CatalogItem.fromFirestore).toList();
        });
  }
}
```

Keep write methods out of the customer repository. A future admin or server repository can own catalog writes.

---

## 8. Riverpod providers

Expose one Firestore instance, one repository, and two streams:

```dart
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return FirestoreCatalogRepository(ref.watch(firestoreProvider));
});

final categoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(catalogRepositoryProvider).watchCategories();
});

final itemsStreamProvider = StreamProvider<List<CatalogItem>>((ref) {
  return ref.watch(catalogRepositoryProvider).watchItems();
});
```

The Browse screen should watch these providers. Do not create a new Firestore listener inside `build()` manually.

For search and category filtering, keep a separate Riverpod state provider:

```dart
final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String?>((ref) => null);
```

Create a derived provider that filters the live item stream:

```dart
final visibleItemsProvider = Provider<AsyncValue<List<CatalogItem>>>((ref) {
  final itemsAsync = ref.watch(itemsStreamProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final categoryId = ref.watch(selectedCategoryProvider);

  return itemsAsync.whenData((items) {
    return items.where((item) {
      final matchesCategory = categoryId == null || item.categoryId == categoryId;
      final matchesQuery = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.restaurant.toLowerCase().contains(query) ||
          item.cuisine.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  });
});
```

Preserve the original `loading`, `error`, and `data` state when deriving filtered results.

---

## 9. Browse integration

Replace mock items only after the Firestore stream provider is ready.

The Browse screen should render the stream as follows:

```dart
final visibleItems = ref.watch(visibleItemsProvider);

return visibleItems.when(
  loading: () => const BrowseSkeleton(),
  error: (error, stack) => CatalogErrorState(
    onRetry: () => ref.invalidate(itemsStreamProvider),
  ),
  data: (items) {
    if (items.isEmpty) {
      return const CatalogEmptyState();
    }
    return RestaurantGrid(items: items);
  },
);
```

### Browse requirements

- [ ] Keep the professional header.
- [ ] Keep the GPS location chip independent from Firestore state.
- [ ] Keep the notification icon.
- [ ] Render Firestore categories.
- [ ] Render Firestore item/restaurant cards.
- [ ] Render cached images with a fallback.
- [ ] Show rating, price, cuisine, delivery time, and badge.
- [ ] Connect the search field to `searchQueryProvider`.
- [ ] Connect category chips to `selectedCategoryProvider`.
- [ ] Show the location-aware heading when GPS has a readable address.
- [ ] Keep Browse usable when GPS is denied.

---

## 10. All Categories integration

The Categories screen should watch `categoriesStreamProvider`.

Render these states:

| Stream state | UI |
|---|---|
| Loading | Category-card shimmer grid |
| Error | Error panel with Retry |
| Empty | Empty state explaining that categories are unavailable |
| Data | Category grid |

When a category is tapped:

```text
Categories
→ set selectedCategoryProvider
→ navigate to /home?categoryId=<categoryId>
→ Browse renders only matching items
```

If using go_router query parameters, synchronize the query parameter with Riverpod when the Browse screen opens. Clear the selected category when the user taps All or removes the filter.

---

## 11. Loading, empty, and error states

### Loading

- [ ] Show shimmer category cards.
- [ ] Show shimmer item cards.
- [ ] Keep the page skeleton aligned with the final card layout.
- [ ] Do not show a blank white screen.

### Empty

Show an informative state for:

- [ ] No categories exist.
- [ ] No active items exist.
- [ ] Search has no matches.
- [ ] Selected category has no items.

Suggested copy:

```text
No dishes found
Try another search or explore a different category.
```

### Error

Show a retryable state for:

- [ ] Firestore permission denied.
- [ ] Network failure.
- [ ] Missing index.
- [ ] Malformed data.
- [ ] Image loading failure.

The Retry action should invalidate the relevant Riverpod provider rather than restarting the entire app.

---

## 12. Firestore security rules

Start with rules that require authentication and prevent customer catalog writes:

```text
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    match /categories/{categoryId} {
      allow read: if request.auth != null;
      allow write: if false;
    }

    match /items/{itemId} {
      allow read: if request.auth != null;
      allow write: if false;
    }

    match /users/{userId} {
      allow read, create, update: if request.auth != null
        && request.auth.uid == userId;
      allow delete: if false;
    }
  }
}
```

Publish rules only after testing the signed-out and signed-in cases. Security rules are evaluated independently of Flutter code, so hiding a screen does not protect a collection by itself.[2]

For a future admin role, do not trust a client-provided `role` field. Use a controlled custom claim or a server-managed role document with rules designed for that role.

---

## 13. Index and query verification

The initial queries use `where('isActive', isEqualTo: true)` and `orderBy('sortOrder')`. If Firestore requests a composite index, create it from the generated Firebase Console link.

Verification checklist:

- [ ] Categories query returns active documents in sort order.
- [ ] Items query returns active documents in sort order.
- [ ] Inactive documents do not appear.
- [ ] A missing index shows a recoverable error rather than a crash.
- [ ] Search does not trigger a Firestore query for every keystroke.
- [ ] Category filtering does not create unnecessary listeners.
- [ ] Firestore listener is disposed when the provider is no longer used.

---

## 14. Testing plan

### Model tests

- [ ] Complete category document converts correctly.
- [ ] Missing category fields use safe defaults.
- [ ] Complete item document converts correctly.
- [ ] Numeric values accept Firestore `int` and `double` values.
- [ ] Missing image URL does not crash a card.
- [ ] Missing badge is accepted.

### Repository tests

Use a fake or emulator Firestore instance:

- [ ] Categories stream returns active categories.
- [ ] Items stream returns active items.
- [ ] Inactive documents are filtered.
- [ ] Stream errors are propagated to Riverpod.
- [ ] Repository does not expose customer catalog write methods.

### Provider tests

- [ ] Loading is represented as `AsyncLoading`.
- [ ] Firestore errors are represented as `AsyncError`.
- [ ] Search filters title, restaurant, and cuisine.
- [ ] Category filtering matches `categoryId`.
- [ ] Search and category filters combine correctly.
- [ ] Clearing filters restores all active items.

### Widget tests

- [ ] Browse renders skeleton while loading.
- [ ] Browse renders cards with Firestore data.
- [ ] Browse renders empty state with no results.
- [ ] Browse renders retry on error.
- [ ] Categories renders its grid.
- [ ] Category tap changes Browse results.
- [ ] Long restaurant names do not overflow.
- [ ] Missing image shows a placeholder.

### Manual device checks

- [ ] Sign in with Firebase OTP.
- [ ] Open Browse after auth.
- [ ] Confirm categories and items load from Firestore.
- [ ] Modify a Firestore item and observe the UI update.
- [ ] Disable network and confirm the error/fallback state.
- [ ] Sign out and confirm protected reads are no longer allowed.

---

## 15. Definition of done

The Firestore catalog milestone is complete when:

- [ ] Firestore database exists in the correct Firebase project.
- [ ] `categories`, `items`, and `users` schemas are documented.
- [ ] At least six categories exist.
- [ ] At least ten active item records exist.
- [ ] Categories and items have stable IDs and consistent field types.
- [ ] Dart models parse Firestore documents defensively.
- [ ] Repositories expose live read streams.
- [ ] Riverpod exposes the streams to Browse and Categories.
- [ ] Browse renders real Firestore data.
- [ ] Search and category filters work on live data.
- [ ] Loading, empty, and error states are polished.
- [ ] Firestore rules require authentication.
- [ ] Customer clients cannot write catalog data.
- [ ] User documents are restricted to their own UID.
- [ ] Missing-index errors are handled.
- [ ] Tests and a real-device verification pass.

---

## 16. Antigravity implementation prompt

Use this instruction as the implementation handoff:

> Implement the MealMate Firestore catalog milestone. Keep Firebase initialization and real Phone OTP authentication intact. Add `cloud_firestore` if needed. Create immutable `Category` and `CatalogItem` models with defensive `fromFirestore` converters. Add `CatalogRepository` and `FirestoreCatalogRepository` with live `snapshots()` streams for active `categories` ordered by `sortOrder` and active `items` ordered by `sortOrder`. Expose both streams through Riverpod `StreamProvider`s. Add derived search and category-filter providers without creating a new Firestore listener for each keystroke. Replace Browse mock data with Firestore stream data and implement polished loading skeleton, empty, error, retry, image fallback, and no-results states. Connect All Categories to the same category stream and navigate to Browse with a category filter. Keep GPS and notification state independent from catalog loading. Add or document Firestore rules requiring `request.auth != null`, allowing read-only access to `categories` and `items`, and restricting `users/{uid}` access to the authenticated UID. Add model, repository, provider, and widget tests. Do not add catalog write operations to the customer mobile app and do not place any service-account key in the Flutter project.

---

## References

[1]: https://firebase.google.com/docs/firestore/query-data/listen "Firebase — Get realtime updates with Cloud Firestore"
[2]: https://firebase.google.com/docs/firestore/security/get-started "Firebase — Get started with Cloud Firestore Security Rules"
[3]: https://firebase.google.com/docs/firestore/query-data/index-overview "Firebase — Index types in Cloud Firestore"
[4]: https://firebase.google.com/docs/flutter/setup "Firebase — Add Firebase to your Flutter app"
