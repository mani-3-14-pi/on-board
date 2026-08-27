# MealMate — Task Split Between Antigravity Gemini 3.7 and Manus

## Purpose

This document divides the MealMate work between **Antigravity Gemini 3.7** and **Manus** so both agents can work without overwriting each other or creating conflicting implementations.

The current milestone ends at:

```text
Firebase setup
→ real Phone OTP
→ Firestore catalog
→ Browse and Categories
→ GPS readable delivery address
→ Firestore security rules
```

**FCM is intentionally excluded.** Do not implement Firebase Cloud Messaging in this milestone.

---

## Ownership summary

| Work area | Owner | Reason |
|---|---|---|
| Firebase Console configuration | Manus with user confirmation | Requires project-level setup and verification |
| Flutter dependency setup | Manus | Prevents package/version conflicts |
| Real Phone OTP | Already completed; Manus maintains | Auth flow is already connected and must not be replaced |
| Firestore schema and seed-data instructions | Manus | Requires consistent data contracts |
| Firestore models and repositories | Manus | Backend/data-layer ownership |
| Riverpod catalog providers | Manus | Shared data contract and live streams |
| Firestore security rules | Manus | Security-sensitive and must be reviewed centrally |
| Professional Login/OTP visual polish | Antigravity | UI-focused work |
| Browse/Home UI layout | Antigravity | Visual quality and responsive design |
| All Categories UI | Antigravity | Visual interaction and navigation presentation |
| GPS permission UX | Antigravity | Device-facing UI and permission interaction |
| GPS service integration | Manus defines contract; Antigravity implements device layer | Avoids mismatched APIs |
| Readable address formatting | Manus defines model/contract; Antigravity displays it | Clear boundary between data and UI |
| FCM | Nobody in this milestone | Explicitly skipped |
| Final integration and verification | Manus | One person should validate the combined result |

---

## Part A — Tasks for Manus

### A1. Flutter and Firebase foundation

Manus owns the project-level setup:

- [ ] Confirm the Firebase project ID and registered Android package.
- [ ] Keep `firebase_core`, `firebase_auth`, `cloud_firestore`, `flutter_riverpod`, and `go_router` configured.
- [ ] Keep `geolocator` and `geocoding` available for GPS.
- [ ] Do not re-add the incompatible `permission_handler` package unless a compatible version is deliberately selected later.
- [ ] Keep `Firebase.initializeApp()` before `runApp`.
- [ ] Run `flutter pub get` and `flutter analyze` after dependency changes.
- [ ] Do not upgrade unrelated packages during this milestone.

Files owned by Manus:

```text
pubspec.yaml
pubspec.lock
lib/main.dart       # only Firebase initialization section
lib/firebase_options.dart
android/app/google-services.json
```

Antigravity must not modify these files unless it asks first.

### A2. Real Phone OTP maintenance

The real Firebase Phone OTP flow is already completed. Manus owns maintenance of:

- [ ] `verifyPhoneNumber()`.
- [ ] `verificationCompleted`.
- [ ] `verificationFailed`.
- [ ] `codeSent`.
- [ ] `codeAutoRetrievalTimeout`.
- [ ] `PhoneAuthProvider.credential()`.
- [ ] `signInWithCredential()`.
- [ ] Firebase auth-state routing.
- [ ] Test-number verification.

Antigravity may improve the visual design of Login and OTP screens, but must not replace real Firebase calls with dummy delays or hard-coded OTP checks.

### A3. Firestore schema

Manus owns the data contract.

Required collections:

```text
categories
items
users
```

Category document:

```text
categories/{categoryId}

name: string
imageUrl: string
itemCount: number
sortOrder: number
isActive: boolean
```

Item document:

```text
items/{itemId}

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

User document:

```text
users/{uid}

phone: string
createdAt: timestamp
updatedAt: timestamp
```

FCM fields are not required because FCM is skipped.

### A4. Firestore repositories and Riverpod

Manus owns:

```text
lib/features/catalog/domain/category.dart
lib/features/catalog/domain/catalog_item.dart
lib/features/catalog/data/catalog_repository.dart
lib/features/catalog/data/firestore_catalog_repository.dart
lib/features/catalog/presentation/providers/catalog_providers.dart
```

Required repository contract:

```dart
abstract interface class CatalogRepository {
  Stream<List<Category>> watchCategories();
  Stream<List<CatalogItem>> watchItems();
}
```

Required provider responsibilities:

- [ ] Stream active categories ordered by `sortOrder`.
- [ ] Stream active items ordered by `sortOrder`.
- [ ] Expose loading, error, and data states.
- [ ] Expose search query state.
- [ ] Expose selected category state.
- [ ] Derive visible items locally from the live item stream.
- [ ] Avoid a new Firestore listener for every keystroke.

Antigravity should consume these providers and should not create direct Firestore queries inside widgets.

### A5. Location data contract

Manus defines the data model and service contract:

```text
lib/features/location/domain/delivery_location.dart
lib/features/location/data/location_service.dart
```

The service must return:

```dart
class DeliveryLocation {
  const DeliveryLocation({
    required this.latitude,
    required this.longitude,
    required this.displayName,
    this.locality,
    this.city,
  });

  final double latitude;
  final double longitude;
  final String displayName;
  final String? locality;
  final String? city;
}
```

The service must distinguish:

- [ ] Location services disabled.
- [ ] Permission denied.
- [ ] Permission permanently denied.
- [ ] Timeout.
- [ ] Reverse-geocoding failure.
- [ ] Successful readable address.

Antigravity consumes this contract and renders the states. Antigravity must not invent a second location model.

### A6. Firestore security rules

Manus owns and publishes the rules:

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

Manus verifies:

- [ ] Signed-out catalog reads fail.
- [ ] Signed-in catalog reads succeed.
- [ ] Catalog writes fail from the customer app.
- [ ] Users cannot read another user’s document.
- [ ] A signed-in user can create/update their own profile document.

---

## Part B — Tasks for Antigravity Gemini 3.7

### B1. Professional visual system

Antigravity owns visual presentation and should improve the screens without changing the data contracts.

- [ ] Use a consistent MealMate color palette.
- [ ] Use clear typography hierarchy.
- [ ] Use consistent spacing and card radii.
- [ ] Use professional button, field, chip, badge, and card styling.
- [ ] Add responsive layouts for narrow and wide screens.
- [ ] Add semantic labels and comfortable touch targets.
- [ ] Avoid raw colors and repeated styling values inside every screen.

Shared UI files may be created under:

```text
lib/core/theme/
lib/core/widgets/
```

Before changing shared theme files, confirm that no Manus task is editing them at the same time.

### B2. Login and OTP visual polish

Antigravity may redesign:

```text
lib/features/auth/presentation/screens/login_screen.dart
lib/features/auth/presentation/screens/otp_screen.dart
lib/features/auth/presentation/widgets/
```

Required visual states:

- [ ] Phone field with country code.
- [ ] Clear validation text.
- [ ] Loading Send OTP button.
- [ ] Disabled button while sending.
- [ ] Six-digit OTP input.
- [ ] Verify loading state.
- [ ] Wrong-code error.
- [ ] Resend countdown.
- [ ] Change-number action.
- [ ] Optional small `Login without OTP (Demo only)` button.

Rules:

- [ ] Do not remove Firebase controller calls.
- [ ] Do not accept `000000` as a universal code.
- [ ] Do not navigate to Browse using a fake login boolean.
- [ ] Keep demo login hidden or disabled in release builds.

### B3. Browse/Home screen

Antigravity owns the visual Browse implementation:

```text
lib/features/catalog/presentation/screens/browse_screen.dart
lib/features/catalog/presentation/widgets/
```

Build:

- [ ] Location header.
- [ ] Notification icon as a visual placeholder only; no FCM implementation.
- [ ] Greeting.
- [ ] Search field.
- [ ] Promotional banner.
- [ ] Horizontal categories.
- [ ] Restaurant/item cards.
- [ ] Rating, price, cuisine, delivery time, and badge.
- [ ] Empty search state.
- [ ] Firestore error state with Retry.
- [ ] Firestore loading skeleton.
- [ ] Image error placeholder.

Use Manus’s `visibleItemsProvider`, `categoriesStreamProvider`, and `itemsStreamProvider`. Do not add direct Firestore reads in the screen.

### B4. All Categories screen

Antigravity owns:

```text
lib/features/catalog/presentation/screens/categories_screen.dart
```

Build:

- [ ] Category-card grid.
- [ ] Category name and count.
- [ ] Loading skeleton.
- [ ] Empty state.
- [ ] Error state with Retry.
- [ ] Pressed/selected feedback.
- [ ] Tap navigation to Browse with the selected category.

The category ID must come from the Firestore `Category` model.

### B5. GPS permission UX and location chip

Antigravity owns the UI around GPS:

```text
lib/features/location/presentation/widgets/location_chip.dart
lib/features/location/presentation/widgets/location_permission_sheet.dart
```

Build these states:

| State | Display | Action |
|---|---|---|
| Initial | `Set delivery location` | Start location request |
| Loading | `Finding your location…` | Disabled while loading |
| Ready | `Koramangala, Bengaluru` | Retry/change location |
| Denied | `Allow location to see nearby restaurants` | Retry |
| Permanent denial | `Location permission is off` | Open settings |
| Services disabled | `Turn on location services` | Open location settings |
| Failed | `Location unavailable` | Retry |

Antigravity should:

- [ ] Show an in-app explanation before the operating-system permission dialog.
- [ ] Show a shimmer while location loads.
- [ ] Keep Browse usable if location fails.
- [ ] Limit the compact address to one or two lines.
- [ ] Avoid displaying raw coordinates.
- [ ] Use `displayName` from `DeliveryLocation`.

### B6. Platform permission declarations

Antigravity may add only the GPS platform declarations:

Android:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

iOS:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>MealMate uses your location to show nearby restaurants and delivery options.</string>
```

Files:

```text
android/app/src/main/AndroidManifest.xml
ios/Runner/Info.plist
```

Do not add background location permission. Do not edit Firebase Gradle configuration.

---

## Shared contracts: do not change casually

These names and responsibilities must remain stable:

```text
Category
CatalogItem
CatalogRepository
categoriesStreamProvider
itemsStreamProvider
visibleItemsProvider
DeliveryLocation
LocationService
LocationState
```

If Antigravity needs a different field or method, update the plan and tell Manus before changing the contract. If Manus changes a provider name or model field, update Antigravity before the UI is integrated.

---

## File ownership rules

| File area | Owner | Other agent rule |
|---|---|---|
| `pubspec.yaml`, lockfile | Manus | Do not edit |
| Firebase options and Google services | Manus | Do not edit |
| `lib/main.dart` Firebase block | Manus | Do not edit |
| Auth repository/controller | Manus | UI may call existing methods only |
| Catalog models/repositories/providers | Manus | UI consumes public APIs only |
| Firestore rules | Manus | Do not alter casually |
| Theme and shared UI | Antigravity | Manus should not overwrite |
| Login/OTP layout | Antigravity | Preserve auth calls |
| Browse and Categories UI | Antigravity | Preserve provider contracts |
| Location service/model | Manus | UI uses the contract |
| Location chip and permission sheet | Antigravity | Preserve state names |
| Android/iOS location declarations | Antigravity | Do not touch Firebase Gradle files |
| FCM | Nobody | Remain out of scope |

---

## Recommended execution order

### Step 1 — Manus first

Manus should complete or verify:

```text
packages
→ Firebase initialization
→ real OTP
→ Firestore schema
→ seed data
→ models
→ repositories
→ Riverpod streams
→ location service contract
→ security rules
```

### Step 2 — Antigravity second

Antigravity should then implement:

```text
professional theme
→ Login/OTP visual polish
→ Browse UI
→ Categories UI
→ location chip
→ permission explanation
→ Android/iOS location declarations
```

### Step 3 — Manus integration check

Manus should verify:

```text
analyze
→ format
→ OTP test
→ Firestore stream test
→ category filter test
→ GPS permission test
→ security-rule test
```

### Step 4 — Final joint check

Both agents should confirm:

- [ ] No dummy OTP remains in the real-auth path.
- [ ] No FCM code was added.
- [ ] Browse does not directly call Firestore.
- [ ] GPS failure does not block Browse.
- [ ] Signed-out catalog access is rejected.
- [ ] The UI remains polished in loading, empty, and error states.
- [ ] No service-account key is in the Flutter repository.

---

## Handoff messages

### Manus → Antigravity

> Firebase initialization is complete. Phone OTP is real and must remain unchanged. Firestore contracts are `Category`, `CatalogItem`, `categoriesStreamProvider`, `itemsStreamProvider`, and `visibleItemsProvider`. Location returns `DeliveryLocation` with `displayName` and explicit permission/service failure states. You can now build the professional Login, OTP, Browse, Categories, and location-chip UI without adding direct Firebase calls to widgets. FCM is out of scope.

### Antigravity → Manus

> UI implementation is complete. Login and OTP still call the existing auth controller. Browse consumes the catalog providers. Categories uses the `Category` model and selected category ID. The location chip consumes `LocationState` and displays `DeliveryLocation.displayName`. Android/iOS location declarations were added only where required. No FCM or service-account credentials were added.

---

## Final definition of done

This divided milestone is complete when:

- [ ] Manus has configured and verified Firebase and Firestore.
- [ ] Real Phone OTP works with the Firebase test number.
- [ ] Firestore categories and items are seeded.
- [ ] Riverpod streams update Browse and Categories.
- [ ] Antigravity has delivered professional Login, OTP, Browse, Categories, and GPS UI.
- [ ] GPS resolves a readable address or shows a safe fallback.
- [ ] Browse remains usable if GPS fails.
- [ ] Firestore rules protect catalog and user data.
- [ ] FCM is not implemented.
- [ ] `flutter analyze` passes.
- [ ] A debug Android build succeeds.
- [ ] The real-device test path is documented and completed.
