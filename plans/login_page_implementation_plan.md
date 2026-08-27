# MealMate Login and OTP — Detailed Implementation Plan

**Document purpose:** Handoff specification for Antigravity to implement the Login and OTP authentication flow.  
**Application:** MealMate food delivery app  
**Platform:** Flutter mobile application  
**Authentication:** Firebase Phone Number Authentication  
**State management:** Riverpod  
**Navigation:** go_router  
**Implementation scope:** Login screen, OTP screen, Firebase Auth integration, auth state, route protection, logout foundation, and user-profile initialization.

---

## 1. Implementation objective

Build the first real working customer flow for MealMate. The customer should be able to enter a phone number, request an OTP, enter the six-digit code, authenticate with Firebase, and arrive at the Browse screen. The UI must look complete and polished, not like a default Flutter form.

The implementation must support both the normal manual OTP path and Android automatic verification when Firebase provides a credential automatically. It must also show clear loading, validation, error, timeout, resend, and success behavior.

```text
Splash / session restoration
        ↓
Login screen
        ↓ Send OTP
OTP verification screen
        ↓ Verify code
Firebase authenticated user
        ↓
User profile initialization
        ↓
go_router redirect
        ↓
Browse screen
```

### 1.1 Non-goals for this implementation

Do not implement restaurant browsing, Firestore catalog streams, cart, checkout, payments, GPS, push notifications, or order tracking in this task. The Login and OTP flow should expose clean extension points for those features, but they belong to later roadmap phases.

---

## 2. Required Firebase setup before coding

Antigravity should verify that the Firebase project is ready before changing application code.

| Setup item | Required action |
|---|---|
| Firebase project | Select the correct MealMate development project |
| FlutterFire | Run `flutterfire configure` from the Flutter project root |
| Firebase initialization | Ensure `firebase_options.dart` exists and Firebase starts before `runApp` |
| Auth provider | Enable **Authentication → Sign-in method → Phone** |
| Android | Confirm application ID and add debug/release SHA-1 and SHA-256 fingerprints |
| iOS | Confirm bundle ID and APNs configuration if iOS is supported |
| Test numbers | Add a fictional Firebase test phone number and fixed six-digit code |
| Firestore | Enable only if creating the `users/{uid}` profile in this task |

The official FlutterFire phone-auth flow uses `verifyPhoneNumber` on native Android and iOS. Its callbacks are `verificationCompleted`, `verificationFailed`, `codeSent`, and `codeAutoRetrievalTimeout`.[1] The implementation must handle all four callbacks.

### 2.1 Required packages

Add the packages if they are not already in `pubspec.yaml`:

```bash
flutter pub add firebase_core
flutter pub add firebase_auth
flutter pub add flutter_riverpod
flutter pub add go_router
```

The Login and OTP UI may use Flutter’s built-in Material 3 fields and buttons. An OTP package is optional. Prefer a custom or focused six-cell OTP input if it gives better visual control and accessibility.

---

## 3. User experience requirements

### 3.1 Visual direction

The Login experience should feel warm, modern, and trustworthy. It should use MealMate branding rather than the default purple Flutter theme.

| Visual area | Requirement |
|---|---|
| Background | Warm cream or very light neutral background |
| Primary color | Food-oriented coral/orange accent for actions |
| Typography | Strong headline, readable body copy, clear field labels |
| Shape language | Soft rounded cards and fields, approximately 16–24 px radius |
| Illustration | Use a lightweight food illustration, logo mark, or decorative food shape; do not block login if the asset is unavailable |
| Button | Full-width, high-contrast, rounded, loading-aware primary button |
| Spacing | Generous vertical rhythm; avoid crowded form layout |
| Feedback | Inline validation and error copy close to the affected control |
| Accessibility | Semantic labels, adequate contrast, large tap targets, keyboard-safe layout |

The Login and OTP screens must remain attractive on smaller devices. Use `SafeArea`, `SingleChildScrollView`, flexible spacing, and keyboard-aware layout. Do not use a fixed-height column that can overflow when the keyboard opens.

### 3.2 Login screen layout

The Login screen should contain the following sections from top to bottom:

1. A compact MealMate brand mark or wordmark.
2. A welcome headline such as “Good food is closer than you think.”
3. Supporting text such as “Sign in to discover restaurants and track every order.”
4. A phone-number input with country code and phone icon.
5. A short consent/privacy message.
6. A full-width “Send OTP” button.
7. A small help or account-security note.

The layout should use a centered content column with a maximum width so it remains polished on tablets and desktop previews. On a phone, the form should occupy most of the available width with consistent horizontal margins.

### 3.3 OTP screen layout

The OTP screen should contain:

1. Back or change-number action.
2. MealMate brand mark or small header.
3. Headline such as “Check your messages.”
4. Supporting copy showing a masked version of the phone number.
5. Six-digit OTP input cells.
6. Inline verification error area.
7. “Verify and continue” primary button.
8. Resend text and countdown.
9. Change phone number action.

The OTP screen should automatically focus the code input when appropriate, but it must not prevent the user from dismissing the keyboard or navigating back.

---

## 4. Proposed project structure

Create or preserve the following structure. Names may be adjusted to match the existing project, but the responsibilities should remain separate.

```text
lib/
├── main.dart
├── app.dart
├── firebase_options.dart
├── core/
│   ├── router/
│   │   └── app_router.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   └── app_spacing.dart
│   ├── errors/
│   │   ├── app_failure.dart
│   │   └── firebase_failure_mapper.dart
│   └── widgets/
│       ├── app_text_field.dart
│       ├── primary_button.dart
│       ├── app_logo.dart
│       └── state_message.dart
└── features/
    └── auth/
        ├── data/
        │   └── auth_repository_impl.dart
        ├── domain/
        │   └── auth_repository.dart
        └── presentation/
            ├── providers/
            │   └── auth_providers.dart
            ├── state/
            │   └── auth_controller_state.dart
            └── screens/
                ├── login_screen.dart
                └── otp_screen.dart
```

The Login and OTP screens must not call `FirebaseAuth.instance` directly. The screens call a Riverpod controller, the controller calls an auth repository, and the repository calls Firebase Auth.

```text
LoginScreen / OtpScreen
          ↓
AuthController
          ↓
AuthRepository
          ↓
FirebaseAuth
```

---

## 5. Domain and failure models

Create a small failure model so Firebase-specific error codes do not leak into UI widgets.

```dart
sealed class AppFailure {
  const AppFailure(this.message);

  final String message;
}

final class InvalidPhoneFailure extends AppFailure {
  const InvalidPhoneFailure() : super('Enter a valid phone number with country code.');
}

final class InvalidOtpFailure extends AppFailure {
  const InvalidOtpFailure() : super('That code is incorrect or expired. Try again.');
}

final class TooManyRequestsFailure extends AppFailure {
  const TooManyRequestsFailure()
      : super('Too many attempts. Please wait and try again later.');
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure() : super('Check your connection and try again.');
}

final class UnknownAuthFailure extends AppFailure {
  const UnknownAuthFailure()
      : super('We could not complete sign-in. Please try again.');
}
```

Map `FirebaseAuthException.code` values to these safe messages in one mapper. Never show raw Firebase exception messages to customers.

---

## 6. Auth repository contract

Create an interface in the domain layer.

```dart
import 'package:firebase_auth/firebase_auth.dart';

abstract interface class AuthRepository {
  Stream<User?> authStateChanges();

  Future<void> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(PhoneAuthCredential credential) onVerificationCompleted,
    required void Function(FirebaseAuthException error) onVerificationFailed,
    required void Function(String verificationId) onTimeout,
    int? forceResendingToken,
  });

  Future<UserCredential> verifyOtp({
    required String verificationId,
    required String smsCode,
  });

  Future<void> signOut();
}
```

The implementation should use `FirebaseAuth.verifyPhoneNumber` for native platforms.

```dart
await _auth.verifyPhoneNumber(
  phoneNumber: phoneNumber,
  verificationCompleted: onVerificationCompleted,
  verificationFailed: onVerificationFailed,
  codeSent: onCodeSent,
  codeAutoRetrievalTimeout: onTimeout,
  forceResendingToken: forceResendingToken,
  timeout: const Duration(seconds: 60),
);
```

The `verificationId` must be retained from `codeSent` until the user completes verification or leaves the flow. The Android resend token may be null on iOS, so the implementation must allow both values.

---

## 7. Riverpod state design

Use Riverpod for auth state and authentication commands. The UI should rebuild from state rather than manually managing multiple unrelated booleans.

### 7.1 Global auth state

```dart
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(firebaseAuthProvider));
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});
```

### 7.2 OTP controller state

The controller state should contain at least:

| State field | Meaning |
|---|---|
| `isLoading` | An OTP request or verification request is running |
| `verificationId` | Firebase session ID needed for manual verification |
| `phoneNumber` | Number being verified, preferably displayed in masked form |
| `resendToken` | Android resend token when Firebase provides one |
| `resendAvailableAt` | Time at which resend becomes available |
| `errorMessage` | Safe user-facing error |
| `isCodeSent` | Firebase confirmed that the code was sent |
| `isVerified` | Verification completed successfully |

Use immutable state and replace the state as commands progress. Do not keep loading state only inside a button widget.

### 7.3 Controller commands

Implement these commands:

```text
sendOtp(phoneNumber)
verifyOtp(smsCode)
resendOtp()
changePhoneNumber()
clearError()
signOut()
```

The controller must ignore a command if the same command is already running. This prevents double taps from creating overlapping verification requests.

---

## 8. Login screen behavior

### 8.1 Form validation

The Login screen uses a `Form` and a `TextFormField`. It should validate before calling Firebase.

Validation rules:

| Condition | Behavior |
|---|---|
| Empty input | Show “Enter your phone number.” |
| Missing country code | Show an international-format hint or prepend the selected country code |
| Invalid characters | Reject unsupported characters after normalization |
| Too short | Show a clear invalid-number message |
| Valid value | Call `sendOtp` |

Normalize the final value before sending it to Firebase. The repository should receive a complete international number such as `+15550101234`, not a display-only local number.

### 8.2 Send OTP interaction

When the user taps Send OTP:

1. Validate the form.
2. Hide the keyboard.
3. Disable the button.
4. Show a compact progress indicator inside the button.
5. Call the Riverpod controller.
6. If `codeSent` fires, store the verification ID and navigate to `/otp`.
7. If verification fails, keep the user on Login and show an inline error.
8. Re-enable the button after success or failure.

The button must not be double-submittable.

### 8.3 Login error presentation

Place the error close to the form or button. Use a small error icon and a short message. Avoid a generic snackbar as the only error surface because the message can disappear before the user understands it.

---

## 9. OTP screen behavior

### 9.1 Code input

The OTP field must accept exactly six numeric characters. It should display six visually distinct cells or boxes and automatically advance focus as digits are entered. Pasting a six-digit code should populate the complete input if the chosen widget supports it.

The Verify button remains disabled until six digits are present. It becomes loading-aware once verification starts.

### 9.2 Verify interaction

When the user taps Verify:

1. Confirm that exactly six digits are present.
2. Confirm that a verification ID is available.
3. Disable the Verify button.
4. Call `verifyOtp` on the controller.
5. On success, allow auth state to update and let go_router redirect to Browse.
6. On incorrect code, keep the OTP screen visible and show an inline error.
7. Re-enable the button so the user can retry.

Do not manually push Browse after successful authentication if the router is already driven by the auth state. This avoids duplicate navigation and keeps route protection centralized.

### 9.3 Resend interaction

Start a 30-second or 60-second countdown after `codeSent`. During the countdown, show text such as “Resend code in 00:28”. When the countdown ends, show “Resend code”.

When Resend is tapped:

1. Disable the resend action.
2. Call `sendOtp` again with the stored phone number.
3. Pass the Android resend token if available.
4. Reset the countdown.
5. Replace the verification ID when Firebase returns a new one.
6. Show an error if the resend request fails.

Firebase may suppress a new SMS when one was recently sent. The UI should communicate that the user can wait and retry rather than presenting an unexplained failure.[1]

### 9.4 Change-number interaction

The Change number action clears the current OTP session and returns to Login. It should not sign the user out because the user is not yet authenticated in this flow.

---

## 10. Router requirements

Create routes for:

```text
/login
/otp
/home
```

The initial route may be `/login` for the first authentication milestone. A later Splash route can be added when session restoration and onboarding are expanded.

The final router should use auth state as its redirect source:

| Auth state | Route | Result |
|---|---|---|
| Unknown/restoring | Any | Show Splash or wait for provider resolution |
| Signed out | `/login` | Allow |
| Signed out | `/otp` | Allow only if an active verification session exists |
| Signed out | `/home` | Redirect to `/login` |
| Signed in | `/login` | Redirect to `/home` |
| Signed in | `/otp` | Redirect to `/home` |
| Signed in | `/home` | Allow |

For the first implementation, it is acceptable to keep `/otp` accessible only after Login navigation, but the router must still prevent direct access to protected Browse routes when signed out.

---

## 11. Firebase user initialization

After successful OTP authentication, create or merge a user profile if Firestore is available.

```text
users/{uid}
  phone
  createdAt
  updatedAt
```

Use a repository method such as:

```dart
Future<void> ensureUserProfile(User user) async {
  await _firestore.collection('users').doc(user.uid).set(
    {
      'phone': user.phoneNumber,
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    },
    SetOptions(merge: true),
  );
}
```

If Firestore is not part of the current Firebase setup, omit this write from the first pass and leave it as a clearly marked extension point. Authentication must still work without profile creation.

---

## 12. Files Antigravity should create or modify

| File | Required change |
|---|---|
| `pubspec.yaml` | Add or verify `firebase_auth`, `firebase_core`, `flutter_riverpod`, and `go_router` |
| `lib/main.dart` | Initialize Firebase and wrap the app in `ProviderScope` |
| `lib/app.dart` | Create `MaterialApp.router` with MealMate theme and router |
| `lib/core/router/app_router.dart` | Define Login, OTP, Browse routes and auth redirect foundation |
| `lib/core/theme/app_theme.dart` | Define Material 3 brand theme |
| `lib/core/theme/app_colors.dart` | Define MealMate color tokens |
| `lib/core/theme/app_spacing.dart` | Define spacing and radius tokens |
| `lib/core/errors/app_failure.dart` | Define safe app failure types |
| `lib/core/errors/firebase_failure_mapper.dart` | Map Firebase error codes to safe UI messages |
| `lib/core/widgets/app_text_field.dart` | Create themed reusable input field |
| `lib/core/widgets/primary_button.dart` | Create loading-aware reusable button |
| `lib/features/auth/domain/auth_repository.dart` | Define auth contract |
| `lib/features/auth/data/auth_repository_impl.dart` | Implement Firebase Phone Auth calls |
| `lib/features/auth/presentation/providers/auth_providers.dart` | Define auth stream and controller providers |
| `lib/features/auth/presentation/state/auth_controller_state.dart` | Define immutable auth/OTP state |
| `lib/features/auth/presentation/screens/login_screen.dart` | Build polished phone-number UI |
| `lib/features/auth/presentation/screens/otp_screen.dart` | Build polished six-digit OTP UI |

---

## 13. Testing requirements

### 13.1 Unit tests

Test phone-number normalization, validation, Firebase error mapping, OTP length validation, resend availability, and any controller transition logic.

### 13.2 Widget tests

Test that Login displays validation for empty input, disables the button while loading, navigates after a simulated code-sent event, and displays a failure message. Test that OTP rejects incomplete codes, displays an incorrect-code error, disables Verify while loading, and enables Resend only after the countdown.

### 13.3 Manual device tests

Use a Firebase test phone number first. Then test a real device flow if the Firebase project and SMS region support it. Verify Android automatic verification where available, manual OTP entry, wrong code, timeout, resend, network interruption, keyboard behavior, Back navigation, and app restart.

---

## 14. Acceptance criteria

The implementation is complete when all of the following are true:

1. The application starts without a Firebase initialization error.
2. The Login screen has a polished MealMate visual design.
3. The phone field validates input before a Firebase request.
4. Send OTP shows a loading state and prevents duplicate taps.
5. Firebase Phone Sign-In is enabled and a test number works.
6. The OTP screen has six numeric cells or an equally clear six-digit input.
7. Verify remains disabled until six digits are entered.
8. Incorrect OTP produces an inline error without closing the screen.
9. Resend is protected by a visible countdown.
10. Android automatic verification is handled when Firebase supplies a credential.
11. Verification timeout leaves manual entry available.
12. Authenticated state is observed through `authStateChanges()`.
13. go_router redirects signed-in users to Browse and signed-out users away from protected routes.
14. Logout can be triggered from a temporary app-bar action or test control and returns to Login.
15. User profile merge is implemented if Firestore is enabled, otherwise a documented extension point remains.
16. `flutter analyze` passes.
17. `dart format --output=none --set-exit-if-changed .` passes.
18. The main Login and OTP flow has been tested on a real device or with a configured Firebase test number.

---

## 15. Suggested implementation order for Antigravity

Implement the work in this order so errors are isolated:

```text
1. Inspect current project and preserve existing generated Firebase files.
2. Add packages and run flutter pub get.
3. Initialize Firebase in main.dart.
4. Create MealMate theme tokens.
5. Create app shell and go_router routes.
6. Create AppFailure and Firebase error mapper.
7. Create AuthRepository interface and Firebase implementation.
8. Create Riverpod auth stream and OTP controller.
9. Build Login screen using mock controller states.
10. Build OTP screen using mock controller states.
11. Connect the real Firebase Phone Auth callbacks.
12. Add auth redirect and logout behavior.
13. Add optional users/{uid} profile merge.
14. Run tests, analyzer, formatter, and manual device verification.
```

Do not continue to restaurant, cart, checkout, or order functionality until this Login and OTP milestone passes the acceptance criteria.

---

## 16. Handoff instruction

Antigravity should implement only this document’s scope. It should not redesign the complete application, add unrelated packages, or build the Browse catalog during this task. If a generated Firebase file or platform configuration is missing, stop and report the exact missing item instead of replacing it with a fake configuration.

The final result should be a clean, polished Login and OTP flow with clear extension points for later MealMate phases.

---

## References

[1]: https://firebase.google.com/docs/auth/flutter/phone-auth "Firebase Authentication — Phone authentication for Flutter"
[2]: https://firebase.google.com/docs/auth/flutter/start "Firebase Authentication — Get started with Firebase Authentication on Flutter"
