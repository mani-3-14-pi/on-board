# MealMate Onboarding TODO Checklist

This checklist converts the onboarding brief into concrete implementation tasks. Complete the sections in order. Items marked **Core** are required for the assignment; items marked **Polish** improve quality and presentation.

## 0. Definition of the finished app

The finished MealMate app must let a user sign in with Firebase Phone OTP, reach a protected Browse screen, see categories and food/restaurant data streamed from Firestore, search and filter results locally, open All Categories, use a GPS-derived delivery location in the header, receive a test push notification, and see polished loading, empty, error, and responsive states.

```text
Login → OTP → Browse → Search/filter → All Categories → filtered Browse
                         ↓
                 GPS location + notifications
```

---

## 1. Environment and project preparation

- [ ] Confirm Flutter SDK is version 3.9 or newer.
- [ ] Confirm Dart, Android Studio, Android SDK, Gradle, and VS Code Flutter/Dart extensions are installed.
- [ ] Connect a real Android phone for GPS, permission, notification, and OTP testing.
- [ ] Confirm Git is configured.
- [ ] Confirm the Flutter project launches before feature work begins.
- [ ] Check that the project has no conflicting `AGENTS.md` instructions.
- [ ] Create a development branch.
- [ ] Create a first baseline commit.
- [ ] Add a clear README with setup and run commands.

Run regularly:

```bash
flutter pub get
flutter analyze
dart format .
flutter test
flutter run
```

If a build cache problem appears:

```bash
flutter clean
flutter pub get
flutter run
```

---

## 2. Firebase project setup

### Firebase products

- [ ] Create or select the MealMate Firebase project.
- [ ] Register the Android application with the exact application ID from the Flutter project.
- [ ] Register the iOS application if iOS is a target.
- [ ] Enable Firebase Authentication.
- [ ] Enable the Phone sign-in provider.
- [ ] Enable Cloud Firestore.
- [ ] Enable Firebase Cloud Messaging.
- [ ] Add Android SHA-1 fingerprint.
- [ ] Add Android SHA-256 fingerprint.
- [ ] Confirm `google-services.json` is current.
- [ ] Confirm `GoogleService-Info.plist` is current if using iOS.
- [ ] Install and configure FlutterFire CLI.
- [ ] Run `flutterfire configure`.
- [ ] Confirm `lib/firebase_options.dart` contains the correct project configuration.

### Firebase OTP test number

- [ ] Add a Firebase Console test phone number.
- [ ] Use the configured development number `+91 99999 99999`.
- [ ] Use the configured test code `000000`.
- [ ] Confirm the app sends the exact E.164 number `+919999999999`.
- [ ] Do not repeatedly test with real SMS when the Firebase test-number facility is available.
- [ ] Remove or protect test credentials before a production release.

---

## 3. Required package setup

- [ ] Add `flutter_riverpod`.
- [ ] Add `go_router`.
- [ ] Add `firebase_core`.
- [ ] Add `firebase_auth`.
- [ ] Add `cloud_firestore`.
- [ ] Add `firebase_messaging`.
- [ ] Add `flutter_local_notifications`.
- [ ] Add `cached_network_image`.
- [ ] Add `geolocator`.
- [ ] Add `geocoding`.
- [ ] Add `permission_handler`.
- [ ] Add `pin_code_fields`.
- [ ] Add `shimmer`.
- [ ] Add `intl`.
- [ ] Add `google_fonts`.
- [ ] Optionally add `carousel_slider`.
- [ ] Optionally add `connectivity_plus`.

Example:

```bash
flutter pub add flutter_riverpod go_router firebase_core firebase_auth cloud_firestore firebase_messaging flutter_local_notifications cached_network_image geolocator geocoding permission_handler pin_code_fields shimmer intl google_fonts
flutter pub add carousel_slider connectivity_plus
```

---

## 4. Project architecture

- [ ] Create `lib/core` for theme, router, constants, utilities, and shared widgets.
- [ ] Create `lib/features/auth`.
- [ ] Create `lib/features/catalog`.
- [ ] Create `lib/features/device`.
- [ ] Create `lib/features/user`.
- [ ] Keep Firebase calls inside repositories.
- [ ] Keep screen code focused on rendering and user actions.
- [ ] Use Riverpod providers instead of spreading `setState` across business logic.
- [ ] Use immutable state classes for auth, catalog, location, and notifications.
- [ ] Create reusable loading, empty, error, button, card, and field widgets.

Target structure:

```text
lib/
├── main.dart
├── app.dart
├── firebase_options.dart
├── core/
│   ├── constants/
│   ├── router/
│   ├── theme/
│   ├── utils/
│   └── widgets/
└── features/
    ├── auth/
    ├── catalog/
    ├── device/
    └── user/
```

---

## 5. Firebase initialization

- [ ] Call `WidgetsFlutterBinding.ensureInitialized()`.
- [ ] Call `Firebase.initializeApp()` before `runApp`.
- [ ] Pass `DefaultFirebaseOptions.currentPlatform`.
- [ ] Wrap the app in `ProviderScope`.
- [ ] Initialize Firebase only once.
- [ ] Do not initialize Firebase from LoginScreen.

Expected shape:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ProviderScope(child: MealMateApp()));
}
```

---

## 6. Real Firebase Phone OTP

### Repository

- [ ] Create an `AuthRepository` interface.
- [ ] Create a Firebase implementation.
- [ ] Expose `authStateChanges()`.
- [ ] Expose `currentUser`.
- [ ] Implement `verifyPhoneNumber()`.
- [ ] Forward `verificationCompleted`.
- [ ] Forward `verificationFailed`.
- [ ] Forward `codeSent`.
- [ ] Forward `codeAutoRetrievalTimeout`.
- [ ] Implement `PhoneAuthProvider.credential()`.
- [ ] Implement `signInWithCredential()`.
- [ ] Implement `signOut()`.
- [ ] Never log OTP codes or verification IDs in release builds.

### Auth controller

- [ ] Store the phone number being verified.
- [ ] Store the Firebase `verificationId`.
- [ ] Store the resend token when Firebase provides it.
- [ ] Track loading state.
- [ ] Track code-sent state.
- [ ] Track error state.
- [ ] Start a 30-second resend countdown.
- [ ] Prevent double taps while a request is running.
- [ ] Handle automatic Android verification.
- [ ] Handle manual OTP verification.
- [ ] Clear verification state when the user changes number.
- [ ] Use `authStateChanges()` as the final login truth.

### Login screen

- [ ] Use the correct country-code selector.
- [ ] Default development testing to `+91` if appropriate.
- [ ] Validate empty and malformed phone values.
- [ ] Strip spaces and non-digit characters.
- [ ] Construct a correct E.164 number.
- [ ] Call the auth controller rather than Firebase directly.
- [ ] Show loading on Send OTP.
- [ ] Disable Send OTP while loading.
- [ ] Navigate to OTP only after Firebase fires `codeSent`.
- [ ] Show Firebase errors inline.
- [ ] Add a small `Login without OTP (Demo only)` button.
- [ ] Show that button only in debug/demo builds.
- [ ] Make demo login local-only.
- [ ] Do not create a fake Firebase user or fake FCM token.
- [ ] Do not show demo login in a production release.

### OTP screen

- [ ] Display the masked phone number.
- [ ] Use six OTP input boxes.
- [ ] Disable Verify until six digits are entered.
- [ ] Call the auth controller for verification.
- [ ] Verify with `signInWithCredential()`.
- [ ] Show incorrect-code error inline.
- [ ] Show a loading indicator while verifying.
- [ ] Disable Verify during verification.
- [ ] Show the 30-second resend countdown.
- [ ] Enable Resend only when allowed.
- [ ] Pass the resend token when available.
- [ ] Support Change number.
- [ ] Handle session-expired errors.
- [ ] Do not navigate to Browse using a local boolean.

---

## 7. go_router navigation and auth guard

- [ ] Define `/login`.
- [ ] Define `/login/otp`.
- [ ] Define `/home`.
- [ ] Define `/categories`.
- [ ] Add a route refresh based on auth state.
- [ ] Redirect signed-out users away from `/home`.
- [ ] Redirect signed-out users away from `/categories`.
- [ ] Redirect signed-in users away from `/login`.
- [ ] Allow `/login/otp` only when an active verification session exists.
- [ ] Pass category filters through a query parameter.
- [ ] Support `/home?categoryId=pizza`.
- [ ] Let Back remove or restore the category filter.
- [ ] Let sign-out return to Login through auth state.
- [ ] Avoid scattered `Navigator.push` navigation hacks.

Expected behavior:

```text
signed out + /home → /login
signed in + /login → /home
category tap → /home?categoryId=<id>
sign out → /login
```

---

## 8. Firestore data model and seed data

### Categories

- [ ] Create `categories` collection.
- [ ] Add `name`.
- [ ] Add `imageUrl`.
- [ ] Add `itemCount`.
- [ ] Add `sortOrder`.
- [ ] Add `isActive`.
- [ ] Add several food categories such as Pizza, Burgers, Asian, Indian, Healthy, and Desserts.

### Items or restaurants

- [ ] Create `items` collection.
- [ ] Add `title`.
- [ ] Add `categoryId`.
- [ ] Add `imageUrl`.
- [ ] Add `price`.
- [ ] Add `rating`.
- [ ] Add `badge`.
- [ ] Add `restaurant`.
- [ ] Add delivery-time fields.
- [ ] Add `isActive`.
- [ ] Add at least six to twelve realistic records.
- [ ] Use safe image URLs with placeholders.

### User profile

- [ ] Create `users/{uid}` after real sign-in.
- [ ] Save `phone`.
- [ ] Save `fcmToken`.
- [ ] Save `createdAt`.
- [ ] Save `updatedAt`.

### Data layer

- [ ] Create category model and converter.
- [ ] Create item/restaurant model and converter.
- [ ] Create catalog repository.
- [ ] Stream categories through Riverpod.
- [ ] Stream items through Riverpod.
- [ ] Handle malformed or missing fields safely.
- [ ] Keep search and category filtering on the client.

---

## 9. Firestore security rules

- [ ] Block category reads when `request.auth == null`.
- [ ] Block item reads when `request.auth == null`.
- [ ] Allow signed-in users to read active catalog data.
- [ ] Allow users to create their own user document.
- [ ] Allow users to read only their own user document.
- [ ] Allow users to update only their own user document.
- [ ] Deny client writes to catalog data for the first version.
- [ ] Test rules using Firebase Emulator or the Firebase Rules simulator.

---

## 10. GPS location implementation

This is a required device feature. GPS is not only something to request; its result must be used visibly in the Browse header.

### 10.1 Platform preparation

- [ ] Add `geolocator`.
- [ ] Add `geocoding`.
- [ ] Add `permission_handler` if the project uses it for permission UX.
- [ ] Add Android location permissions to `AndroidManifest.xml`.
- [ ] Add iOS location usage descriptions to `Info.plist`.
- [ ] Confirm the application explains why location improves delivery.
- [ ] Test with location services disabled.
- [ ] Test on a real phone.

Android permission entries should be reviewed for the target SDK. iOS must include a clear location usage description such as “MealMate uses your location to show the delivery area and nearby restaurants.”

### 10.2 Location service class

- [ ] Create `LocationService` in `features/device/data`.
- [ ] Add a method to check whether location services are enabled.
- [ ] Add a method to check permission status.
- [ ] Request permission when status is denied.
- [ ] Detect permanently denied permission.
- [ ] Provide an action to open app settings.
- [ ] Read the current position with high or balanced accuracy.
- [ ] Add a timeout so the screen never waits forever.
- [ ] Reverse-geocode latitude and longitude with `placemarkFromCoordinates`.
- [ ] Convert the result into a short display label.
- [ ] Return a stable fallback when permission or GPS fails.
- [ ] Do not expose raw coordinates as the visible header text.

Suggested service flow:

```text
check location service
      ↓
check permission
      ↓
request permission if needed
      ↓
get current Position
      ↓
reverse-geocode coordinates
      ↓
return “Koramangala, Bengaluru” or fallback text
```

### 10.3 Location state

Create explicit states:

- [ ] Initial/not requested.
- [ ] Permission request in progress.
- [ ] Location loading.
- [ ] Permission denied.
- [ ] Permission permanently denied.
- [ ] Location services disabled.
- [ ] Geocoding failed.
- [ ] Location ready with a readable address.

### 10.4 Browse header usage

- [ ] Start location loading when Browse opens, or when the user taps the location chip.
- [ ] Show a small shimmer while the address is loading.
- [ ] Show the resolved address in the location chip.
- [ ] Show a fallback such as `Set delivery location` when permission is denied.
- [ ] Add a retry or change-location action.
- [ ] Keep the rest of Browse usable if GPS is unavailable.
- [ ] Use the location result to describe the restaurant area, for example “Popular near Koramangala”.
- [ ] Do not make Firestore querying depend on exact GPS coordinates for this assignment.
- [ ] Store the location only locally unless user consent and a later product requirement justify persistence.

Example visual states:

```text
Loading:  “Finding your location…”
Success:  “Koramangala, Bengaluru”
Denied:   “Set delivery location”
Disabled: “Turn on location services”
Error:    “Location unavailable · Retry”
```

### 10.5 GPS acceptance tests

- [ ] Permission prompt appears only when appropriate.
- [ ] Allowing permission shows a readable address.
- [ ] Denying permission shows a useful fallback.
- [ ] Permanently denying permission shows an Open Settings action.
- [ ] Turning off device location shows a clear message.
- [ ] Geocoding failure does not crash Browse.
- [ ] Browse cards remain visible when location fails.
- [ ] Location chip has a loading, success, and fallback state.

---

## 11. Browse screen implementation

- [ ] Build the top location header.
- [ ] Add the notification bell.
- [ ] Add greeting text.
- [ ] Add search field.
- [ ] Add client-side search notifier.
- [ ] Add promotional banner carousel.
- [ ] Add page dots.
- [ ] Add horizontal category strip.
- [ ] Add See all link.
- [ ] Add responsive restaurant card grid.
- [ ] Use `GridView.builder` with `childAspectRatio` on wider screens.
- [ ] Use a one-column list when two columns would overflow.
- [ ] Add cached image loading and error placeholders.
- [ ] Add image badges with `Stack` and `Positioned`.
- [ ] Show restaurant name, cuisine, rating, delivery time, and badge.
- [ ] Add shimmer cards while Firestore is loading.
- [ ] Add empty state when no item matches.
- [ ] Add error state with Retry.
- [ ] Add pull-to-refresh if useful.
- [ ] Add an app-bar menu with Logout.
- [ ] Confirm no text or badge overflows on narrow devices.

---

## 12. All Categories screen implementation

- [ ] Create the `/categories` route.
- [ ] Build an image-based category grid.
- [ ] Show category name.
- [ ] Show item or restaurant count.
- [ ] Add pressed and selected feedback.
- [ ] Add semantic labels.
- [ ] Navigate to `/home?categoryId=<id>` on tap.
- [ ] Make Browse read and apply the query parameter.
- [ ] Confirm Back restores the expected list.
- [ ] Add loading skeletons.
- [ ] Add an empty state.
- [ ] Add an error state with Retry.

---

## 13. Notifications implementation

- [ ] Add `firebase_messaging`.
- [ ] Add `flutter_local_notifications`.
- [ ] Request notification permission where required.
- [ ] Obtain the FCM token after real sign-in.
- [ ] Save the token to `users/{uid}`.
- [ ] Register foreground message handling.
- [ ] Show foreground messages with local notifications.
- [ ] Handle background notification taps.
- [ ] Handle terminated-state notification taps.
- [ ] Add a notification route contract.
- [ ] Make a test notification open Browse.
- [ ] Keep the notification bell visually present in Browse.
- [ ] Show an unread badge only when there are unread updates.
- [ ] Handle denied notification permission without crashing.

Future order notifications can use the same route contract:

```text
notification payload → route name + optional entity ID → go_router destination
```

---

## 14. Professional UI and accessibility

- [ ] Use a central MealMate color palette.
- [ ] Use a central typography system.
- [ ] Use consistent spacing tokens.
- [ ] Use consistent corner radii.
- [ ] Use consistent button heights and touch targets.
- [ ] Use a restrained shadow system.
- [ ] Use strong visual hierarchy.
- [ ] Keep important actions visually prominent.
- [ ] Use readable contrast.
- [ ] Avoid raw color values scattered in screens.
- [ ] Add semantic labels to icons and cards.
- [ ] Ensure tap targets are comfortable.
- [ ] Test light and dark surfaces if dark mode is supported.
- [ ] Test common phone widths.
- [ ] Test keyboard opening on Login and OTP.
- [ ] Test text scaling where possible.

---

## 15. Loading, empty, and error states

- [ ] Auth loading state.
- [ ] OTP sending loading state.
- [ ] OTP verification loading state.
- [ ] Incorrect OTP inline error.
- [ ] Resend countdown state.
- [ ] Categories shimmer.
- [ ] Browse shimmer.
- [ ] Empty search result state.
- [ ] Empty category state.
- [ ] Firestore error state.
- [ ] Image error placeholder.
- [ ] Location permission state.
- [ ] Location failure state.
- [ ] Notification permission fallback.
- [ ] Offline banner if `connectivity_plus` is used.

No screen should be blank, frozen, or crash when data is unavailable.

---

## 16. Testing checklist

### Unit tests

- [ ] Phone formatting.
- [ ] Phone validation.
- [ ] Firebase error mapping.
- [ ] Auth controller `codeSent` transition.
- [ ] Auth controller verification-failed transition.
- [ ] Auth controller automatic-verification transition.
- [ ] OTP verification state.
- [ ] Resend countdown.
- [ ] Search filtering.
- [ ] Category filtering.
- [ ] Location state transitions.
- [ ] Notification payload parsing.

### Widget tests

- [ ] Login validation messages.
- [ ] Send OTP loading and disabled state.
- [ ] OTP six-digit button state.
- [ ] Inline wrong-code error.
- [ ] Browse shimmer.
- [ ] Browse empty state.
- [ ] Browse card rendering.
- [ ] Categories grid rendering.
- [ ] Category tap route.
- [ ] Location fallback.
- [ ] Demo login visibility in debug mode.

### Device tests

- [ ] Firebase test-number login on Android.
- [ ] Wrong OTP.
- [ ] Resend after countdown.
- [ ] Sign out and auth redirect.
- [ ] GPS permission granted.
- [ ] GPS permission denied.
- [ ] GPS services disabled.
- [ ] Foreground notification.
- [ ] Notification tap.
- [ ] Narrow phone layout.
- [ ] Larger phone layout.

---

## 17. Final review and Git delivery

- [ ] Run `dart format .`.
- [ ] Run `flutter analyze`.
- [ ] Fix all analyzer errors.
- [ ] Review remaining analyzer info messages.
- [ ] Run unit and widget tests.
- [ ] Build a debug APK.
- [ ] Test on a real Android phone.
- [ ] Confirm no secret credentials are committed.
- [ ] Confirm demo login is hidden or disabled in release builds.
- [ ] Confirm Firebase test numbers are documented as development-only.
- [ ] Confirm Firestore security rules are deployed.
- [ ] Remove debug logging.
- [ ] Check all image URLs.
- [ ] Check all loading and empty states.
- [ ] Check all navigation paths.
- [ ] Commit by milestone.
- [ ] Push the branch to Git.

Suggested commit sequence:

```text
chore: configure Flutter and Firebase
feat: add real phone OTP authentication
feat: add Firestore catalog streams
feat: add Browse screen
feat: add All Categories screen
feat: add GPS location header
feat: add FCM notification handling
test: cover auth and catalog states
fix: polish responsive and error states
```

---

## Recommended implementation order

```text
1. Firebase and Flutter environment
2. Packages and project architecture
3. Real Firebase Phone OTP
4. go_router auth guard
5. Firestore models, seed data, and rules
6. Browse UI with loading/empty/error states
7. All Categories and category route filter
8. GPS permission, position, geocoding, and Browse header usage
9. FCM token and notification tap handling
10. UI polish and accessibility
11. Tests and real-device verification
12. Git cleanup and delivery
```

The most important dependency rule is: **authentication must work before protected Firestore reads are tested; Firestore streams must work before Browse states are finalized; GPS must be treated as a resilient enhancement to Browse rather than a reason to block the entire screen.**
