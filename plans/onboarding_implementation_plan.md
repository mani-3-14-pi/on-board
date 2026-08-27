# MealMate — Complete Onboarding Implementation Plan

## 1. Purpose

This document converts every requirement from `Flutter-Onboarding-Three-Screens.pdf` into a concrete implementation plan for **MealMate**, a food-delivery application. The goal is to demonstrate the required Flutter, state-management, navigation, Firebase, UI, and device concepts in one coherent product.

The app will contain a complete phone-login flow and two primary product screens: **Browse** and **All Categories**. The selected subject is food delivery, so Browse will show nearby restaurants, ratings, delivery times, promotional banners, and category filtering. All Categories will show cuisine cards and return to Browse with the selected cuisine filter.

The project should be implemented in stages. The UI must be polished and responsive, while backend and device integrations must be real enough to demonstrate the assignment topics rather than being simulated permanently.

---

## 2. Requirements from the brief

| Brief requirement | MealMate implementation |
|---|---|
| Flutter SDK 3.9+ | Use a current stable Flutter SDK compatible with Dart 3 and Material 3 |
| Riverpod | Manage auth, Firestore streams, search text, OTP state, and category filters |
| go_router | Define `/login`, `/home`, and `/categories` routes with an auth redirect |
| Firebase Auth | Implement phone-number login, OTP verification, resend countdown, and signed-in state |
| Firestore | Stream categories and food/restaurant documents; filter results on the client |
| Real UI | Build a polished Browse screen and All Categories screen with grids, cards, badges, banners, and skeletons |
| Device features | Request location permission, resolve GPS to a readable address, and handle FCM notifications |
| Testing discipline | Use `flutter pub get`, `flutter analyze`, `flutter run`, `flutter clean` when required, and `dart format .` before commits |
| Firebase free tier | Use Firebase Console test phone numbers during development to avoid SMS quota usage |

---

## 3. Product scope

### In scope

The implementation includes a production-shaped Flutter structure, Firebase initialization, phone OTP authentication, protected navigation, Firestore streams, client-side search and category filtering, Browse, All Categories, location header, push-notification entry points, responsive layouts, and loading/empty/error states.

### Out of scope for this assignment

Restaurant-owner tools, driver tools, real payments, real order placement, live delivery tracking, a production REST API, advanced recommendation algorithms, and production analytics are not required for the three-screen onboarding brief. They may be added later without changing the core structure.

### Development subject

The food-delivery subject is fixed. The required screen mapping is:

```text
Login & OTP  →  all authentication logic
Browse       →  restaurant and food discovery UI
All Categories → cuisine/category UI
```

---

## 4. User journey

```text
App launch
   ↓
authStateChanges() restores the session
   ↓
Signed out ──→ /login
   │             ↓ phone validation
   │             ↓ send OTP
   │             ↓ /login/otp
   │             ↓ verify code
   ↓
Signed in ──→ /home
                 ├── client-side search
                 ├── category filter
                 ├── location chip
                 ├── notification bell
                 └── /categories
                       └── tap cuisine → /home?categoryId=...
```

The authentication stream is the source of truth. Screens must not decide that a user is signed in only because a button was tapped. The router listens to the auth state and redirects accordingly.

---

## 5. Required packages

Add the required packages in logical groups. Optional packages should be added only if they improve the implementation without introducing unnecessary risk.

| Package | Required role | Priority |
|---|---|---:|
| `flutter_riverpod` | Providers, notifiers, auth and Firestore state | Required |
| `go_router` | Route table, auth guard, query parameters | Required |
| `firebase_core` | Firebase initialization | Required |
| `firebase_auth` | Phone OTP authentication | Required |
| `cloud_firestore` | Category and item streams | Required |
| `firebase_messaging` | FCM token and notification handling | Required |
| `flutter_local_notifications` | Foreground notification presentation | Required |
| `cached_network_image` | Network images and placeholders | Required |
| `geolocator` | Current GPS position | Required |
| `geocoding` | Convert coordinates to readable address | Required |
| `permission_handler` | Location and notification permission prompts | Required |
| `pin_code_fields` | Six-box OTP input | Required |
| `shimmer` | Loading skeletons | Required |
| `intl` | Currency, date, and number formatting | Required |
| `google_fonts` | Consistent typography | Required |
| `carousel_slider` | Promotional banner carousel | Optional; `PageView` is acceptable |
| `connectivity_plus` | Offline banner | Optional |

Install with:

```bash
flutter pub add flutter_riverpod go_router firebase_core firebase_auth cloud_firestore firebase_messaging flutter_local_notifications cached_network_image geolocator geocoding permission_handler pin_code_fields shimmer intl google_fonts
flutter pub add carousel_slider connectivity_plus
```

Then configure the Firebase project with:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

---

## 6. Firebase configuration

### 6.1 Firebase project

Create or select the MealMate Firebase project. Register the Android application using the exact Android application ID from `android/app/build.gradle` or `android/app/build.gradle.kts`. Register iOS only if iOS is part of the delivery target.

Enable these Firebase products:

- Authentication.
- Cloud Firestore.
- Cloud Messaging.

Phone authentication requires platform-specific setup. Android needs SHA-1 and SHA-256 fingerprints in Firebase Project Settings. iOS needs the appropriate APNs and push-notification configuration if phone verification or notification behavior requires it.

### 6.2 Phone test number

In Firebase Console, open **Authentication → Sign-in method → Phone** and add a fictional test phone number and fixed verification code. For the current project, the development test can be:

```text
Phone: +91 99999 99999
Code:  000000
```

The app must send the complete E.164 number:

```text
+919999999999
```

Never use a real phone number repeatedly during development when the Firebase test-number feature is available.

### 6.3 Firestore seed data

Create these collections manually in the Firebase Console:

```text
categories/{categoryId}
  name:        string
  imageUrl:    string
  itemCount:   number
  sortOrder:   number
  isActive:    boolean

items/{itemId}
  title:       string
  categoryId:  string
  imageUrl:    string
  price:       number
  rating:      number
  badge:       string
  restaurant:  string
  deliveryMin: number
  deliveryMax: number
  isActive:    boolean

users/{uid}
  phone:       string
  fcmToken:    string
  createdAt:   timestamp
```

For the food-delivery subject, `items` can represent restaurant cards in the first version. If the product later separates restaurants and menu items, introduce a `restaurants` collection without changing the Browse provider contract.

### 6.4 Firestore security rules

Signed-out users must not read application data. Signed-in users may read active categories and items. Users may read and update only their own user document.

A starting rules shape is:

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
      allow read, update: if request.auth != null
        && request.auth.uid == userId;
      allow create: if request.auth != null
        && request.auth.uid == userId;
    }
  }
}
```

Review and tighten these rules before production. The important assignment behavior is that signed-out users cannot read categories or items.

---

## 7. Feature-first folder structure

The implementation should follow this structure:

```text
lib/
├── main.dart
├── app.dart
├── firebase_options.dart
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   ├── router/
│   │   └── app_router.dart
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_spacing.dart
│   │   └── app_theme.dart
│   ├── utils/
│   │   ├── validators.dart
│   │   └── firebase_error_mapper.dart
│   └── widgets/
│       ├── loading_skeleton.dart
│       ├── app_error_state.dart
│       ├── empty_state.dart
│       ├── restaurant_card.dart
│       └── category_card.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── auth_repository.dart
│   │   │   └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   └── auth_user.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   ├── auth_providers.dart
│   │       │   └── auth_controller.dart
│   │       ├── screens/
│   │       │   ├── login_screen.dart
│   │       │   └── otp_screen.dart
│   │       └── widgets/
│   │           ├── phone_field.dart
│   │           └── otp_input.dart
│   ├── catalog/
│   │   ├── data/
│   │   │   ├── catalog_repository.dart
│   │   │   └── catalog_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── category.dart
│   │   │   └── catalog_item.dart
│   │   └── presentation/
│   │       ├── providers/catalog_providers.dart
│   │       ├── screens/browse_screen.dart
│   │       ├── screens/categories_screen.dart
│   │       └── widgets/
│   ├── device/
│   │   ├── data/location_service.dart
│   │   ├── data/notification_service.dart
│   │   └── presentation/providers/device_providers.dart
│   └── user/
│       ├── data/user_repository.dart
│       └── presentation/providers/user_providers.dart
└── l10n/
```

The UI must not call Firebase directly. Screens call providers, providers call repositories, and repositories call Firebase services.

---

## 8. Riverpod implementation

### 8.1 Auth stream

Create one provider that exposes `FirebaseAuth.instance.authStateChanges()`:

```dart
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});
```

The router watches this provider or reads the repository’s current state. The provider must distinguish loading, signed out, and signed in states.

### 8.2 Auth notifier

The authentication notifier owns:

- Phone number validation.
- `verificationId` storage.
- OTP loading state.
- OTP error state.
- Resend countdown.
- Code-sent state.
- Verification completion.
- Cleanup when the user changes the phone number.

The UI uses `ref.watch(authControllerProvider)` to rebuild and `ref.read(authControllerProvider.notifier)` to invoke actions. Avoid using `setState` for auth state.

### 8.3 Catalog providers

Create a `StreamProvider` for categories and another for items. Add a notifier for search text and selected category ID. Filter the streamed list on the client:

```text
Firestore stream → provider state → local search/category filter → UI
```

This directly demonstrates the brief’s requirement that filtering is performed on the client and does not need a backend query for every keystroke.

### 8.4 Location and notification providers

Location provider states should include permission denied, permission denied forever, loading, success with readable address, and error. Notification provider states should include token available, permission pending, permission denied, and message received.

---

## 9. go_router implementation

Create a central route table:

```text
/login
/login/otp
/home
/categories
```

Use a redirect rule:

```text
No Firebase user + protected route → /login
Firebase user + /login             → /home
Firebase user + /login/otp         → /home only if no active verification session
```

Pass a category filter through the route:

```text
/home?categoryId=pizza
```

When the user taps a cuisine card on All Categories, navigate to Browse with the category ID. The Browse screen reads the query parameter and filters the list. Back should restore the previous unfiltered state when the user returns to the normal Home route.

Logout must be a deliberate action inside the app-bar menu or profile menu. After `signOut()`, the auth stream changes and go_router redirects to Login without manual navigation hacks.

---

## 10. Screen implementation details

### 10.1 Login and OTP — all logic

#### Login state

The Login screen contains:

- MealMate logo and concise value proposition.
- Country-code selector, defaulted to the target development market `+91`.
- Phone input with numeric keyboard.
- Validation for empty, too-short, and malformed numbers.
- Send OTP button.
- Disabled button and progress indicator during submission.
- Inline error message for Firebase errors.
- Terms and privacy copy.

When the user taps Send OTP, trim non-digits, combine the selected country code with the local number, convert to E.164, and call `verifyPhoneNumber()` through the repository.

#### OTP state

The OTP screen contains:

- Masked phone number.
- Six-box input using `pin_code_fields`.
- Verify button disabled until six digits are entered.
- Inline incorrect-code error.
- 30-second resend countdown.
- Resend button enabled only after the countdown.
- Change-number action.
- Loading state and double-tap prevention.
- Automatic Android verification handling.

The demo Firebase code is `000000`; production behavior must use the code delivered by Firebase.

#### Successful sign-in

After verification:

1. The Firebase auth stream becomes signed in.
2. Create or update `users/{uid}`.
3. Request notification permission when appropriate.
4. Save the FCM token to the user document.
5. Navigate through the auth guard to `/home`.

### 10.2 Browse — all UI

Browse is the primary showcase screen. It must use a vertical scroll with clear section hierarchy:

1. Header row with location chip, readable address, and notification bell.
2. Greeting and short discovery message.
3. Search field with client-side filtering.
4. Promotional banner carousel with page dots.
5. Horizontal category strip with a See all action.
6. Restaurant card grid or responsive list.
7. Empty state when search/category filtering has no matches.
8. Shimmer skeleton while Firestore data is loading.
9. Logout in an app-bar or overflow menu.

Each restaurant card must show:

- Image with a safe placeholder.
- Restaurant name.
- Cuisine or food type.
- Rating.
- Delivery time.
- Delivery fee or free-delivery label.
- Badge such as Bestseller, Popular, or New.

Use `GridView.builder` with an appropriate `childAspectRatio` on wider layouts. On narrow devices, use a one-column list if two columns would cause text overflow. Use `Expanded` and `Flexible` wherever text competes with icons or badges.

### 10.3 All Categories — all UI

All Categories contains a polished grid of cuisine cards. Each card must include:

- Image or illustrated background.
- Cuisine name.
- Item or restaurant count.
- Strong selected/pressed treatment.
- Accessible semantic label.

When a category is tapped, navigate to `/home?categoryId=...`. Browse applies the filter. Back returns to the previous Browse state or removes the filter. Keep the category query parameter in the route rather than storing navigation state in a global singleton.

---

## 11. Device features

### 11.1 Location

Request location permission with a short explanation before the system prompt. Handle all outcomes:

| State | UI |
|---|---|
| Permission not requested | Explain why the location is useful and show Allow action |
| Permission granted | Read GPS, reverse-geocode, show address chip |
| Permission denied | Show manual fallback text such as “Set delivery location” |
| Permanently denied | Show action to open app settings |
| Service disabled | Explain that device location must be enabled |
| Lookup failure | Keep a stable fallback location and show a retry action |

The Browse header must never become blank or crash if location is unavailable.

### 11.2 Notifications

Configure Firebase Cloud Messaging and local notifications. The implementation must:

- Request notification permission where required.
- Obtain and save the FCM token after sign-in.
- Handle foreground messages using local notifications.
- Handle notification taps from background and terminated states.
- Navigate to the correct destination, such as `/home` or a future order route.
- Show a notification bell in Browse.

For the onboarding demo, a test notification can open Browse. The code should be structured so an order-specific route can be added later.

---

## 12. UI engineering skills to demonstrate

The reviewer should be able to see these techniques in the code and the running app:

| Skill | Where it appears |
|---|---|
| `GridView.builder` and `childAspectRatio` | Browse restaurant cards and All Categories |
| Horizontal `ListView` inside vertical scroll | Categories strip and banner area |
| `PageView` or `carousel_slider` with dots | Promotional banner carousel |
| `Stack` and `Positioned` | Card badges, favorite buttons, banner decorations |
| `Expanded` and `Flexible` | Header text, card metadata, responsive rows |
| Central theme tokens | `app_theme.dart`, no scattered raw colors |
| Loading/empty/error widgets | Browse, Categories, Auth, Location |
| `CustomScrollView` and slivers | Optional stretched Browse experience |
| Responsive design | One-column mobile fallback and wider grid layout |
| Accessibility | Semantic labels, sufficient contrast, large touch targets |

---

## 13. State and error matrix

| Feature | Loading | Empty | Error | Success |
|---|---|---|---|---|
| Phone login | Disabled button + spinner | N/A | Inline invalid-number/Firebase error | OTP screen opens |
| OTP verify | Disabled button + spinner | N/A | Inline wrong-code message | Auth stream signs in |
| Categories | Shimmer category cards | No categories message | Retry panel | Category grid |
| Browse items | Shimmer restaurant cards | No matching restaurants | Retry panel | Filtered cards |
| Location | Address shimmer | Set-location prompt | Permission/location message | Address chip |
| Notifications | Bell progress state | No unread badge | Silent fallback | Notification list/open action |

No failure should crash the application. Errors should be visible, specific, and recoverable.

---

## 14. Implementation phases

### Phase 0 — Environment and Firebase setup

Install Flutter SDK 3.9+, Android Studio, VS Code extensions, FlutterFire CLI, Git, and a real Android phone. Configure Firebase, register the app, enable Auth/Firestore/FCM, add Android fingerprints, create the test phone number, and run `flutterfire configure`.

**Exit criteria:** Firebase options generated, test number saved, `flutter pub get` succeeds, and the app launches.

### Phase 1 — Project foundation

Create the feature-first folder structure, central theme, app constants, Riverpod scope, go_router route table, reusable widgets, and analysis configuration.

**Exit criteria:** App starts with a stable theme and route table, and `flutter analyze` has no errors.

### Phase 2 — Login and OTP logic

Implement repository methods, auth state stream, notifier state, phone validation, OTP input, resend countdown, inline error handling, automatic verification, user document creation, and auth redirects.

**Exit criteria:** Firebase test number can sign in, wrong code shows inline error, resend is rate-limited, and logout returns to Login.

### Phase 3 — Firestore data layer

Create domain models, converters, repositories, Firestore streams, seed categories/items, and security rules.

**Exit criteria:** Signed-in users see streamed data; signed-out users cannot read it; malformed documents do not crash the UI.

### Phase 4 — Browse UI

Build the location header, search field, banners, category strip, restaurant cards, filters, skeletons, empty state, errors, and logout menu.

**Exit criteria:** Browse matches the design direction, filters client-side, has no overflow, and works at common phone sizes.

### Phase 5 — All Categories UI

Build the category grid, counts, images, route query parameter, filtered Browse behavior, and Back restoration.

**Exit criteria:** Tapping a category filters Browse and returning restores the expected list.

### Phase 6 — Device features

Add location permission/GPS/geocoding and FCM token/notification handling. Connect the header location chip and notification tap navigation.

**Exit criteria:** Permission denial is handled gracefully, a readable address appears when permission is granted, and a test push opens the intended screen.

### Phase 7 — Quality, tests, and delivery

Run format, analyze, tests, real-device checks, visual checks, and Git commits. Remove debug text, check accessibility, and document setup.

**Exit criteria:** The app is demonstrable end-to-end, stable on a real Android phone, and ready for review.

---

## 15. Git and daily workflow

Use small commits such as:

```text
chore: configure Firebase and project foundation
feat: add phone OTP authentication flow
feat: add Firestore catalog providers
feat: build Browse screen UI
feat: build All Categories screen
feat: add location and notification services
fix: handle empty and error states
```

Before every commit:

```bash
flutter pub get
flutter analyze
dart format .
flutter test
```

When a build behaves inconsistently:

```bash
flutter clean
flutter pub get
flutter run
```

Push the branch after each meaningful milestone so the implementation remains recoverable.

---

## 16. Acceptance checklist

### Environment

- Flutter SDK is 3.9+.
- Android Studio, Android SDK, emulator, and Gradle are available.
- Flutter/Dart VS Code extensions are installed.
- FlutterFire CLI is configured.
- A real Android device is available for location, notifications, and phone verification.
- Firebase test phone number is configured.

### Architecture

- Riverpod is used for application state.
- go_router owns navigation and auth redirects.
- Screens do not call Firebase directly.
- Firestore data is streamed through repositories/providers.
- All colors and text styles come from the central theme.
- Loading, empty, and error states are separate reusable widgets.

### Login and OTP

- Phone number validation works.
- Country code and local number form an E.164 number.
- Send OTP shows loading and prevents double taps.
- Six-box OTP input works.
- Wrong code shows an inline error.
- Resend is disabled for 30 seconds.
- Firebase test number signs in successfully.
- Auth state redirects signed-out users to Login.
- Sign-out redirects signed-in users to Login.

### Browse and Categories

- Browse has location chip and notification bell.
- Search filters results on the client.
- Banner carousel has page dots.
- Category strip includes a See all action.
- Restaurant cards show images, names, ratings, delivery time, and badges.
- Shimmer appears while loading.
- Empty state appears when no results match.
- All Categories has image, name, and count.
- Category selection filters Browse through a route parameter.
- Back restores the unfiltered list.
- No overflow occurs on narrow screens.

### Device features

- Location permission states are handled.
- A readable address appears when GPS succeeds.
- A manual fallback exists when permission is denied.
- FCM token is saved after sign-in.
- Foreground notifications use local notifications.
- Notification taps open the correct screen.

---

## 17. Final implementation outcome

When this plan is complete, the reviewer can launch MealMate, sign in with a Firebase test number, observe auth-protected routing, view Firestore-backed food-delivery content, search and filter Browse results, open All Categories, filter Browse by cuisine, see a GPS-derived location header, and receive a test notification that opens the intended screen.

The result demonstrates all six assignment topics in one coherent application: **Riverpod** for state, **go_router** for navigation and auth guards, **Firebase Auth** for phone OTP, **Firestore** for streamed data and rules, **real UI engineering** for Browse and Categories, and **device features** for location and notifications.
