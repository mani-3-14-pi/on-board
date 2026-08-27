# MealMate — Focused Implementation Plan: Firebase → OTP → Firestore → GPS → Security

## Goal

Complete only the required onboarding path from Firebase setup through GPS and Firestore security. **FCM, payments, orders, admin tools, and advanced backend work are intentionally skipped.**

The fastest realistic flow is:

```text
Firebase setup
→ Real Phone OTP
→ Firestore catalog data
→ Browse reads live data
→ Categories filter Browse
→ GPS readable delivery address
→ Firestore security rules
→ Fast verification
```

This plan assumes the Firebase project and Android app already exist, Phone Authentication is enabled, the Android Firebase file is present, and the Flutter app currently runs.

> The 15–20 minute target is realistic for configuration and a minimal demonstration when Firebase is already created. It is not realistic for production-grade testing, extensive UI polish, or a large catalog.

---

## Scope and exclusions

### Implement now

| Area | Required result |
|---|---|
| Flutter/Firebase | Firebase initializes before the app starts |
| Authentication | Real Phone OTP request and verification |
| Firestore | Read-only categories and items catalog |
| Browse | Live Firestore cards with search/filter state |
| Categories | Category grid that filters Browse |
| GPS | Permission, current position, reverse-geocoded address |
| Security | Authenticated read rules and user-document ownership |

### Skip for this milestone

- [ ] Firebase Cloud Messaging and FCM tokens.
- [ ] Push notification permissions.
- [ ] Payment gateway.
- [ ] Order creation backend.
- [ ] Restaurant/admin write tools.
- [ ] Background GPS tracking.
- [ ] Live map navigation.
- [ ] Production caching strategy.
- [ ] Complex server-side search.

Do not install or configure FCM during this milestone. Do not let the absence of FCM affect Browse or GPS.

---

## 0–3 minutes: confirm packages and initialization

### Packages

Keep only the packages needed for this milestone:

```bash
flutter pub add firebase_core firebase_auth cloud_firestore flutter_riverpod go_router geolocator geocoding cached_network_image shimmer
flutter pub get
```

Do not add `permission_handler` for this milestone. `geolocator` handles the location permission flow and removing the incompatible package avoids Android Gradle issues.

### Firebase initialization

`main.dart` must contain the following shape:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ProviderScope(child: MealMateApp()));
}
```

Run:

```bash
flutter pub get
flutter analyze
```

If `flutter analyze` passes, continue. Do not spend this time upgrading unrelated packages.

---

## 3–6 minutes: confirm Firebase Console

Use Firebase project:

```text
on-boarding-ce2bc
```

### Authentication

Confirm:

```text
Authentication
→ Sign-in method
→ Phone
→ Enabled
```

For development, use the configured test number:

```text
Phone: +91 99999 99999
Code:  000000
```

In the app, select `+91`, enter `9999999999`, and send. The app must construct:

```text
+919999999999
```

If testing with a real Indian number, India must be allowed in the Firebase SMS region policy. The Firebase test number is preferred because it does not send a real SMS.

### Firestore

Create the database if it does not exist:

```text
Firestore Database
→ Create database
```

Choose a nearby region. Use test mode only long enough to create the initial data and publish the final rules in this plan.

---

## 6–9 minutes: create the minimum Firestore catalog

Create these collections:

```text
categories
items
users
```

### Categories

Create six documents with stable IDs:

```text
categories/pizza
categories/burgers
categories/indian
categories/asian
categories/healthy
categories/desserts
```

Each document must contain:

```text
name: string
imageUrl: string
itemCount: number
sortOrder: number
isActive: boolean
```

Example:

```text
name: "Pizza"
imageUrl: "https://picsum.photos/600/400?random=10"
itemCount: 24
sortOrder: 1
isActive: true
```

### Items

Create at least six documents, ideally one for each category. Each document must contain:

```text
title: string
categoryId: string
imageUrl: string
price: number
rating: number
restaurant: string
cuisine: string
deliveryMin: number
deliveryMax: number
badge: string or null
isActive: boolean
sortOrder: number
```

Example:

```text
title: "Margherita Pizza"
categoryId: "pizza"
imageUrl: "https://picsum.photos/600/400?random=20"
price: 299
rating: 4.7
restaurant: "Roma Kitchen"
cuisine: "Italian"
deliveryMin: 25
deliveryMax: 35
badge: "Popular"
isActive: true
sortOrder: 1
```

The `categoryId` must exactly match an existing category document ID. Prices and ratings must be numbers, not formatted strings.

### Users

Do not manually create user documents. Create `users/{uid}` in code only after real Firebase OTP login succeeds.

---

## 9–12 minutes: add Dart models and repositories

Create:

```text
lib/features/catalog/domain/category.dart
lib/features/catalog/domain/catalog_item.dart
lib/features/catalog/data/catalog_repository.dart
lib/features/catalog/data/firestore_catalog_repository.dart
lib/features/catalog/presentation/providers/catalog_providers.dart
```

### Model requirements

- [ ] Use immutable fields.
- [ ] Use the Firestore document ID as `id`.
- [ ] Parse numeric fields through `num` and convert to `int` or `double`.
- [ ] Use safe defaults for missing optional values.
- [ ] Never crash the whole list because one image URL or badge is missing.

### Repository contract

```dart
abstract interface class CatalogRepository {
  Stream<List<Category>> watchCategories();
  Stream<List<CatalogItem>> watchItems();
}
```

### Required queries

```dart
_firestore
    .collection('categories')
    .where('isActive', isEqualTo: true)
    .orderBy('sortOrder')
    .snapshots();
```

```dart
_firestore
    .collection('items')
    .where('isActive', isEqualTo: true)
    .orderBy('sortOrder')
    .snapshots();
```

Use `snapshots()` so Browse updates when Firestore data changes. Keep customer catalog access read-only in the repository.

### Riverpod providers

Create:

```dart
final categoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(catalogRepositoryProvider).watchCategories();
});

final itemsStreamProvider = StreamProvider<List<CatalogItem>>((ref) {
  return ref.watch(catalogRepositoryProvider).watchItems();
});

final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String?>((ref) => null);
```

Create a derived `visibleItemsProvider` that filters the live item list by title, restaurant, cuisine, and `categoryId`. Do not create a Firestore listener on every keystroke.

---

## 12–14 minutes: connect Browse and Categories

### Browse

Replace mock catalog data with the Riverpod providers.

Render these states:

| State | UI |
|---|---|
| Loading | Shimmer restaurant cards |
| Data | Restaurant/item cards |
| Empty | “No dishes found” with filter reset |
| Error | Error message and Retry button |

Each card should show:

```text
Image
Badge if present
Title
Restaurant
Cuisine
Rating
Delivery time
Price
```

Use `cached_network_image` with a local icon or colored placeholder when an image fails.

### Search

Bind the search field to `searchQueryProvider`. Match against:

```text
title
restaurant
cuisine
```

Search should update the visible list locally from the already-streamed items.

### Categories

Watch `categoriesStreamProvider` and render a grid. When a category is tapped:

```text
selectedCategoryProvider = category.id
navigate to /home?categoryId=<category.id>
```

Browse must read the query parameter or provider state and show only matching items. Add an All button that clears the category filter.

---

## 14–17 minutes: implement GPS and readable delivery address

### Packages and platform setup

Android manifest:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

For iOS, add this to `ios/Runner/Info.plist` if iOS is a target:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>MealMate uses your location to show nearby restaurants and delivery options.</string>
```

Do not add background location permission.

### Service

Create:

```text
lib/features/location/data/location_service.dart
lib/features/location/domain/delivery_location.dart
lib/features/location/presentation/providers/location_providers.dart
lib/features/location/presentation/widgets/location_chip.dart
```

The service must:

1. Check whether location services are enabled.
2. Check current permission.
3. Request permission when status is denied.
4. Detect permanent denial.
5. Read the current position with balanced accuracy.
6. Apply a timeout of approximately 15 seconds.
7. Reverse-geocode with `placemarkFromCoordinates`.
8. Format locality and city into a short address.
9. Return a fallback instead of crashing.

### Readable address formatting

Use this priority:

```text
subLocality → locality → administrativeArea
```

Remove empty and duplicate values. Display at most two parts:

```text
Koramangala, Bengaluru
```

Fallback text:

```text
Set delivery location
```

### Location states

```text
initial
loading
ready
servicesDisabled
permissionDenied
permissionPermanentlyDenied
failed
```

### Browse usage

The GPS result must be visible in the Browse header:

```text
Deliver to
Koramangala, Bengaluru
```

Use these fallbacks:

| Situation | Header text | Action |
|---|---|---|
| Loading | `Finding your location…` | Disabled while loading |
| Ready | Readable locality/city | Retry/change action |
| Denied | `Set delivery location` | Request again |
| Permanent denial | `Location permission is off` | Open settings |
| Services off | `Turn on location services` | Open location settings |
| Error | `Location unavailable` | Retry |

Start GPS loading when Browse opens, but never block Firestore catalog rendering on GPS. If GPS fails, restaurant cards must remain usable.

Do not implement background tracking or store exact coordinates in Firestore in this milestone.

---

## 17–19 minutes: apply Firestore security rules

Publish these rules in Firebase Console:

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

These rules mean:

- Signed-out users cannot read catalog data.
- Signed-in users can read categories and items.
- Customers cannot modify catalog records.
- A user can access only their own user document.

After publishing, sign in with OTP before opening Browse. A signed-out Firestore read should fail; a signed-in read should succeed.

---

## 19–20 minutes: fast verification

Run:

```bash
flutter pub get
dart format lib
flutter analyze
flutter run
```

Verify this minimum path:

```text
1. App starts without a Firebase initialization error.
2. Select +91 and enter the Firebase test number.
3. Enter OTP 000000.
4. Browse opens after Firebase authentication.
5. Categories load from Firestore.
6. Items load from Firestore.
7. Search filters the visible items.
8. Category tap filters Browse.
9. Browse header shows a GPS address or safe fallback.
10. Firestore rules reject signed-out catalog reads.
```

Do not spend the 20-minute window on FCM, payments, order persistence, admin writes, or advanced UI polish.

---

## Definition of done

This milestone is complete when:

- [ ] Real Firebase OTP still works.
- [ ] Firestore exists in the correct project.
- [ ] Six categories are seeded.
- [ ] At least six items are seeded.
- [ ] Models parse the data safely.
- [ ] Repositories expose live streams.
- [ ] Riverpod exposes catalog streams and filters.
- [ ] Browse displays live Firestore data.
- [ ] Categories filters Browse.
- [ ] GPS permission and position lookup work.
- [ ] A readable address appears in the Browse header.
- [ ] GPS failure does not block Browse.
- [ ] FCM is intentionally not implemented.
- [ ] Security rules are published.
- [ ] `flutter analyze` passes.
- [ ] The minimum device verification path succeeds.

## Recommended handoff prompt

> Implement only the MealMate milestone described in `implementation_plan_until_gps_security.md`. Keep real Firebase Phone OTP working. Do not implement FCM. Add Firestore categories, items, and user-profile support; create defensive models; add read-only repositories and Riverpod live stream providers; replace Browse mock data with Firestore data; implement search and category filtering; add loading, empty, and error states; implement GPS permission and reverse-geocoded readable delivery address in the Browse header; keep GPS failures non-blocking; publish the provided Firestore rules; and run formatting, analysis, tests, and a debug build. Do not add catalog write operations or service-account keys to the Flutter app.

## References

[1]: https://firebase.google.com/docs/firestore/query-data/listen "Firebase — Get realtime updates with Cloud Firestore"
[2]: https://firebase.google.com/docs/firestore/security/get-started "Firebase — Get started with Cloud Firestore Security Rules"
[3]: https://pub.dev/packages/geolocator "geolocator package"
[4]: https://pub.dev/packages/geocoding "geocoding package"
[5]: https://firebase.google.com/docs/auth/flutter/phone-auth "Firebase — Phone Auth for Flutter"
