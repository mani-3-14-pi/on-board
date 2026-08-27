# MealMate — Real-Time Firebase OTP Implementation Guide

## Objective

Replace the current dummy OTP flow with real Firebase Phone Authentication. The app must send a real verification request through Firebase, receive the verification callback, display the OTP screen, verify the code with Firebase, and react to the real signed-in authentication state.

Also add a small **Login without OTP** button for demonstrations. This button must be clearly labelled as a demo action and must never pretend to be real Firebase authentication. It should create only a local demo session and must be disabled or hidden in production builds.

> **Important:** Real OTP login and demo login are two different paths. Real OTP must use Firebase. Demo login must be local-only and must never bypass security in a production release.

---

## 1. Current problem

The UI-only app currently behaves like this:

```text
Phone number entered
        ↓
A local delay is shown
        ↓
OTP screen opens
        ↓
Only 000000 is accepted locally
        ↓
Browse screen opens
```

This is not real authentication because Firebase is not contacted. The dummy delay and hard-coded `000000` verification must be removed from the real-auth path.

The desired behavior is:

```text
Phone number entered
        ↓
FirebaseAuth.verifyPhoneNumber()
        ↓
Firebase sends an SMS or uses a Firebase Console test number
        ↓
Firebase returns verificationId through codeSent
        ↓
OTP screen opens
        ↓
User enters the SMS code
        ↓
PhoneAuthProvider.credential(verificationId, smsCode)
        ↓
FirebaseAuth.signInWithCredential()
        ↓
authStateChanges() reports a signed-in user
        ↓
Router opens Browse
```

---

## 2. Firebase Console setup

### 2.1 Enable Phone Authentication

Open Firebase Console and select the MealMate project.

Navigate to:

```text
Authentication
  → Sign-in method
  → Phone
  → Enable
```

Save the provider configuration.

### 2.2 Configure a development test number

For development, add a Firebase test number instead of repeatedly sending real SMS messages:

```text
Phone number: +91 99999 99999
Verification code: 000000
```

When testing, the app must send the exact E.164 value:

```text
+919999999999
```

Test numbers do not send a real SMS. Firebase accepts the configured fixed code. Remove or replace test numbers before production release.

### 2.3 Register the Android app

Confirm that the Android application ID in the Flutter project exactly matches the registered Firebase Android app. Add the SHA-1 and SHA-256 fingerprints in:

```text
Project settings
  → Your apps
  → Android app
  → SHA certificate fingerprints
```

Use the debug SHA fingerprints for local development and release fingerprints for production builds.

### 2.4 Configure FlutterFire

From the Flutter project root:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

The command should generate or update `lib/firebase_options.dart` and connect the correct Android/iOS application identifiers.

### 2.5 Required packages

```bash
flutter pub add firebase_core firebase_auth flutter_riverpod go_router
```

Then retrieve packages:

```bash
flutter pub get
```

### 2.6 Firebase initialization

Initialize Firebase exactly once before `runApp`:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ProviderScope(child: MealMateApp()));
}
```

Do not initialize Firebase inside a screen or inside the Login button callback.

---

## 3. Remove the dummy OTP behavior

Remove these behaviors from the production authentication path:

| Dummy behavior | Required replacement |
|---|---|
| `Future.delayed` pretending to send OTP | `FirebaseAuth.verifyPhoneNumber()` |
| Accepting only local `000000` | `signInWithCredential()` using the user-entered Firebase code |
| Opening Browse directly after a local check | Wait for Firebase auth state to become signed in |
| Local `sent = true` as the source of truth | Store a Firebase verification session in the auth controller |
| Local sign-in flag | `FirebaseAuth.currentUser` and `authStateChanges()` |
| Generic fake success | Firebase result or mapped Firebase error |

The fixed code `000000` should appear only in a development/test-number explanation or test documentation. It must not be used as a universal production bypass.

---

## 4. Recommended auth architecture

Use the following layers:

```text
LoginScreen / OtpScreen
          ↓
AuthController (Riverpod Notifier)
          ↓
AuthRepository interface
          ↓
FirebaseAuthRepository
          ↓
FirebaseAuth
```

The screen is responsible for rendering fields and calling actions. The controller is responsible for loading, errors, verification-session state, and transitions. The repository is the only layer that calls Firebase Authentication.

Recommended files:

```text
lib/features/auth/
├── data/
│   ├── auth_repository.dart
│   └── firebase_auth_repository.dart
├── domain/
│   └── auth_session.dart
└── presentation/
    ├── providers/
    │   ├── auth_providers.dart
    │   └── auth_controller.dart
    ├── screens/
    │   ├── login_screen.dart
    │   └── otp_screen.dart
    └── widgets/
        ├── phone_field.dart
        └── otp_input.dart
```

---

## 5. Repository contract

Create an abstraction so the screens do not depend directly on Firebase:

```dart
abstract interface class AuthRepository {
  Stream<User?> authStateChanges();
  User? get currentUser;

  Future<void> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(FirebaseAuthException error) onVerificationFailed,
    required void Function(PhoneAuthCredential credential) onVerificationCompleted,
    required void Function(String verificationId) onAutoRetrievalTimeout,
    int? forceResendingToken,
  });

  Future<UserCredential> verifyOtp({
    required String verificationId,
    required String smsCode,
  });

  Future<void> signOut();
}
```

The exact function signature may be simplified, but the repository must expose every important Firebase callback to the controller.

---

## 6. Real `verifyPhoneNumber()` implementation

The Firebase repository should call the real API:

```dart
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Future<void> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(FirebaseAuthException error) onVerificationFailed,
    required void Function(PhoneAuthCredential credential) onVerificationCompleted,
    required void Function(String verificationId) onAutoRetrievalTimeout,
    int? forceResendingToken,
  }) {
    return _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      forceResendingToken: forceResendingToken,
      verificationCompleted: onVerificationCompleted,
      verificationFailed: onVerificationFailed,
      codeSent: onCodeSent,
      codeAutoRetrievalTimeout: onAutoRetrievalTimeout,
    );
  }

  @override
  Future<UserCredential> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return _auth.signInWithCredential(credential);
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
```

Never log the verification ID or SMS code in release builds.

---

## 7. Auth controller state

The controller needs explicit state rather than multiple booleans spread across widgets.

```dart
class AuthState {
  const AuthState({
    this.isLoading = false,
    this.isCodeSent = false,
    this.verificationId,
    this.resendToken,
    this.phoneNumber,
    this.errorMessage,
    this.secondsRemaining = 0,
    this.isDemoSession = false,
  });

  final bool isLoading;
  final bool isCodeSent;
  final String? verificationId;
  final int? resendToken;
  final String? phoneNumber;
  final String? errorMessage;
  final int secondsRemaining;
  final bool isDemoSession;
}
```

The controller must:

1. Validate the phone number before calling the repository.
2. Prevent duplicate Send OTP requests while loading.
3. Clear old errors before a new request.
4. Save the `verificationId` received from `codeSent`.
5. Save the resend token when Firebase provides one.
6. Start a 30-second local resend countdown.
7. Handle automatic Android verification.
8. Handle manual OTP verification.
9. Clear the session after successful sign-in or when changing the number.
10. Expose friendly error text to the UI.

### Sending the OTP

```dart
Future<void> sendOtp(String phoneNumber) async {
  if (state.isLoading) return;

  state = state.copyWith(
    isLoading: true,
    errorMessage: null,
    phoneNumber: phoneNumber,
  );

  await repository.sendOtp(
    phoneNumber: phoneNumber,
    onCodeSent: (verificationId, resendToken) {
      state = state.copyWith(
        isLoading: false,
        isCodeSent: true,
        verificationId: verificationId,
        resendToken: resendToken,
        secondsRemaining: 30,
      );
      startResendCountdown();
    },
    onVerificationCompleted: (credential) async {
      try {
        await repository.signInWithCredential(credential);
        state = state.copyWith(isLoading: false);
      } on FirebaseAuthException catch (error) {
        state = state.copyWith(isLoading: false, errorMessage: mapAuthError(error));
      }
    },
    onVerificationFailed: (error) {
      state = state.copyWith(isLoading: false, errorMessage: mapAuthError(error));
    },
    onAutoRetrievalTimeout: (verificationId) {
      state = state.copyWith(isLoading: false, verificationId: verificationId);
    },
  );
}
```

The controller API may use `AsyncNotifier` or another Riverpod pattern, but the callback responsibilities must remain the same.

### Verifying the OTP

```dart
Future<void> verifyOtp(String smsCode) async {
  final verificationId = state.verificationId;
  if (verificationId == null || smsCode.length != 6 || state.isLoading) return;

  state = state.copyWith(isLoading: true, errorMessage: null);

  try {
    await repository.verifyOtp(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    state = state.copyWith(isLoading: false);
  } on FirebaseAuthException catch (error) {
    state = state.copyWith(
      isLoading: false,
      errorMessage: mapAuthError(error),
    );
  }
}
```

Do not navigate to Browse directly inside `verifyOtp` after a successful response if go_router already listens to auth state. Let `authStateChanges()` and the router perform the final redirect.

---

## 8. Error mapping

Map Firebase error codes to useful messages:

| Firebase error | User-facing message |
|---|---|
| `invalid-phone-number` | “Enter a valid phone number with the correct country code.” |
| `missing-phone-number` | “Enter your phone number to continue.” |
| `too-many-requests` | “Too many attempts. Please wait and try again later.” |
| `quota-exceeded` | “SMS quota reached. Use the configured Firebase test number during development.” |
| `invalid-verification-code` | “That code is incorrect. Check the SMS and try again.” |
| `session-expired` | “This code expired. Request a new verification code.” |
| `credential-already-in-use` | “This phone number is already linked to another account.” |
| `network-request-failed` | “Check your internet connection and try again.” |
| Any other code | “We could not complete sign-in. Please try again.” |

Show the mapped message inline on the relevant screen. Do not show raw Firebase exception text to the customer.

---

## 9. Login screen changes

Replace the UI-only `sendCode()` method. The new method should:

1. Validate the local number.
2. Remove spaces, dashes, and non-digit characters.
3. Combine the selected country code with the local number.
4. Send the complete E.164 number to the controller.
5. Render the controller loading state.
6. Navigate to OTP only after `codeSent` is received.

Example:

```dart
void onSendOtp() {
  if (!formKey.currentState!.validate()) return;

  final localNumber = phoneController.text.replaceAll(RegExp(r'\D'), '');
  final fullNumber = '$_selectedCountryCode$localNumber';

  ref.read(authControllerProvider.notifier).sendOtp(fullNumber);
}
```

For the current Firebase test number, the country code must be `+91` and the local number must be `9999999999`. The app must send `+919999999999`.

### Login without OTP button

Add a visually secondary small button under the primary Send OTP button:

```dart
TextButton(
  onPressed: kDebugMode
      ? () => ref.read(authControllerProvider.notifier).startDemoSession()
      : null,
  child: const Text('Login without OTP (Demo only)'),
)
```

Recommended presentation:

- Use a small text button, not the same visual weight as Send OTP.
- Label it explicitly as “Demo only”.
- Add a small caption: “Skips Firebase and uses local preview data.”
- Show it only in debug builds or behind a development configuration flag.
- Never expose it in a production release.

A demo session should set a local state such as `isDemoSession = true` and route to the Browse preview. It must not write a fake Firebase user, fake token, or fake production user document.

If the router requires an authenticated state to open Browse, use a separate demo-preview route such as:

```text
/demo/home
```

This is safer than pretending the local demo session is a Firebase user.

---

## 10. OTP screen changes

The OTP screen must receive the phone number only for display. The verification ID must remain in the controller state, not in a text field or a URL visible to the user.

The Verify button should:

- Remain disabled until six digits are entered.
- Remain disabled while Firebase is verifying.
- Call `verifyOtp(code)` from the controller.
- Render the controller error inline.
- Not navigate manually to Browse after verification.

The Resend button should:

- Remain disabled while the 30-second countdown is active.
- Call `sendOtp` again with the same phone number after the countdown.
- Pass the Firebase resend token when available.
- Restart the countdown after a new `codeSent` callback.

The Change number action should clear the verification session and return to Login.

---

## 11. Auth-aware routing

The router should observe Firebase auth state and protect the real app routes.

Expected rules:

```text
Signed out + /home       → /login
Signed out + /categories → /login
Signed in + /login       → /home
Signed in + /login/otp   → allow only with an active verification session
Demo session + /demo/*  → allow local preview routes
```

The router must refresh when the auth stream changes. After `signInWithCredential()` succeeds, the Firebase stream changes and the router redirects to Browse.

Do not use a boolean in LoginScreen as the permanent login source of truth.

---

## 12. User profile and FCM token

After the Firebase auth stream reports a signed-in user:

1. Read the user UID and phone number.
2. Create or update `users/{uid}`.
3. Request notification permission at the appropriate time.
4. Obtain the FCM token.
5. Save the token to the user document.
6. Store the server timestamp for `createdAt` or `updatedAt`.

Do not perform these operations for the local “Login without OTP” demo session. The demo session is preview-only.

Suggested document:

```text
users/{uid}
  phone: string
  fcmToken: string
  createdAt: server timestamp
  updatedAt: server timestamp
```

---

## 13. Android and iOS verification checklist

### Android

- Phone provider is enabled.
- Firebase Android package ID matches the Flutter app.
- SHA-1 is registered.
- SHA-256 is registered.
- `google-services.json` is current.
- The app is rebuilt after Firebase configuration changes.
- Play Integrity configuration is reviewed if required by the project.
- The test phone number is configured in Firebase Console.
- The device has network access.

### iOS

- Bundle ID matches Firebase.
- `GoogleService-Info.plist` is current.
- APNs configuration is complete for notification-related behavior.
- Push capability is enabled in Xcode when required.
- Testing is performed on a real iOS device when simulator behavior is insufficient.

---

## 14. Testing plan

### Manual test flow

1. Enable Phone Sign-In in Firebase Console.
2. Configure the Firebase test number `+91 99999 99999` with code `000000`.
3. Launch the app.
4. Confirm Login is visible when signed out.
5. Select `+91`.
6. Enter `9999999999`.
7. Tap Send OTP once.
8. Confirm the loading state prevents a second tap.
9. Confirm the OTP screen opens only after Firebase calls `codeSent`.
10. Enter `000000` for the configured test number.
11. Confirm Firebase reports a signed-in user.
12. Confirm the router opens Browse.
13. Confirm the user document is created or updated.
14. Sign out.
15. Confirm the router returns to Login.
16. Repeat with a wrong code and verify the inline error.
17. Repeat with an invalid number and verify the validation/error message.
18. Test resend after the 30-second countdown.
19. Test Login without OTP and confirm it opens only the demo preview path.
20. Build a release version and confirm the demo button is hidden or disabled.

### Unit and widget tests

Test the following without real SMS:

- Phone number formatting.
- Empty and invalid phone validation.
- Firebase error mapping.
- `codeSent` state transition.
- Verification-failed state transition.
- Automatic-verification success transition.
- Wrong OTP error state.
- Resend countdown.
- Double-tap prevention.
- Demo session route behavior.
- Demo button hidden when `kDebugMode` is false.
- Auth redirect behavior.

Use a fake `AuthRepository` in tests. Do not make network calls from unit tests.

---

## 15. Common causes of failure

| Symptom | Likely cause | Fix |
|---|---|---|
| Generic sign-in error | Wrong country code or malformed E.164 number | Select `+91` and send `+919999999999` |
| Test number does not work | Number/code differs from Firebase Console | Match the configured test number exactly |
| Real SMS never arrives | Phone provider, quota, region, or platform configuration | Check Firebase Console and SHA fingerprints |
| Android verification fails | SHA-1/SHA-256 missing | Add fingerprints and rebuild |
| OTP screen opens too early | UI navigates before `codeSent` | Navigate from controller state after callback |
| Wrong code always succeeds | Dummy `000000` logic remains | Remove local code comparison from real path |
| Browse opens without Firebase user | Direct navigation or fake auth boolean | Let authStateChanges and router redirect control access |
| Resend sends duplicate requests | Countdown or loading guard missing | Disable button during loading and countdown |
| App crashes on Firebase exception | Exception is not caught | Catch `FirebaseAuthException` and map it |
| Demo login appears in release | No build-mode guard | Use `kDebugMode` or a secure environment flag |

---

## 16. Implementation order

```text
1. Confirm Firebase project and Phone provider setup.
2. Add or verify firebase_core and firebase_auth.
3. Initialize Firebase before runApp.
4. Create the AuthRepository abstraction.
5. Implement FirebaseAuthRepository with verifyPhoneNumber.
6. Add authStateChanges provider.
7. Replace dummy sendCode with controller.sendOtp.
8. Store verificationId from codeSent.
9. Replace local 000000 comparison with signInWithCredential.
10. Add auto-verification handling.
11. Add resend token and countdown.
12. Add Firebase error mapping.
13. Update go_router auth redirects.
14. Add user document and FCM token after sign-in.
15. Add small debug-only Login without OTP button.
16. Test with Firebase Console test number.
17. Run analyzer, tests, and a real-device build.
18. Hide demo login from release builds.
```

---

## 17. Definition of done

The real OTP implementation is complete when:

- The dummy delay is removed from the real-auth path.
- The hard-coded OTP check is removed from the real-auth path.
- Firebase is initialized before the app starts.
- `verifyPhoneNumber()` is called with a correctly formatted number.
- The OTP screen opens after Firebase’s `codeSent` callback.
- The verification ID is stored safely in controller state.
- The entered SMS code is verified with `signInWithCredential()`.
- Automatic Android verification is handled.
- Wrong codes show inline errors.
- Resend is rate-limited by a countdown.
- Firebase auth state controls routing.
- The user profile and FCM token are saved after real sign-in.
- The small demo-login button is clearly labelled, local-only, and unavailable in release builds.
- A Firebase test number completes the full flow.
- `flutter analyze` and the relevant tests pass.

## References

[1]: https://firebase.google.com/docs/auth/flutter/phone-auth "Firebase — Authenticate with Firebase on Android using a Phone Number"
[2]: https://firebase.google.com/docs/auth/flutter/start "Firebase — Get Started with Firebase Authentication on Flutter"
[3]: https://firebase.google.com/docs/auth/flutter/manage-users "Firebase — Manage Users in Firebase"
[4]: https://firebase.google.com/docs/auth/ios/phone-auth "Firebase — Phone Number Authentication for Apple Platforms"
[5]: https://firebase.google.com/docs/auth/android/phone-auth "Firebase — Phone Number Authentication for Android"
