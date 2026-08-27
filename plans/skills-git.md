# MealMate — Useful GitHub and Agent Skills

**Purpose:** Record the skills already available in the Flutter project and identify which ones are useful for the MealMate food delivery application.

**Project location:** `food_delivery/.agents/skills/`  
**Important note:** These are local project skills already present in the repository. They are not all external packages, and they should not all be installed or used at the same time.

---

## 1. Existing skills found in the project

| Skill | Available in project | Usefulness for MealMate | Recommended phase |
|---|---:|---|---|
| `firebase-basics` | Yes | General Firebase project concepts, initialization, configuration, and product setup | Phase 1 and Phase 3 |
| `firebase-project-setup` | Yes | Connect Flutter platforms to Firebase and handle project configuration | Phase 1 and Phase 3 |
| `firebase-auth-basics` | Yes | Implement phone authentication, OTP verification, auth state, and sign-out | Phase 3 |
| `firebase-ai-logic-basics` | Yes | Firebase AI-related workflows; not needed for the core food delivery app | Optional future phase |
| `firebase-app-hosting-basics` | Yes | Firebase App Hosting concepts; not needed for the mobile Flutter MVP | Optional deployment phase |
| `firebase-crashlytics` | Yes | Crash reporting and production diagnostics | Phase 8 |
| `extension-to-functions-codebase` | Yes | Extend or integrate codebase functionality through reusable functions or extensions | Use only when a specific integration requires it |
| `xcode-project` | Yes | iOS/Xcode project setup and platform configuration | Phase 3 if iOS is supported |

The most useful skills for the immediate project are `firebase-basics`, `firebase-project-setup`, and `firebase-auth-basics`. These directly support the first backend milestone: connecting the Flutter app to Firebase and making phone/OTP login work.

---

## 2. Recommended skills by roadmap phase

### Phase 1 — Base structure and design system

Use `firebase-basics` only for understanding the Firebase project relationship and basic configuration. Firebase should not yet control the UI behavior in this phase. The main work remains Flutter folder structure, theme, reusable widgets, and app startup.

Use the project’s existing codebase-extension skill only if it contains instructions for preserving the current project structure. Do not introduce Firebase authentication logic during the base UI phase.

### Phase 2 — UI and navigation shell

No Firebase-specific skill is required for the temporary UI phase. The screens can use local mock data and placeholder actions. This keeps the UI review independent from backend configuration and allows visual quality to be scored before authentication is connected.

### Phase 3 — Working Firebase Phone and OTP login

This is where the Firebase skills become important. Use `firebase-project-setup` to verify the Firebase project, FlutterFire configuration, Android package ID, SHA fingerprints, iOS bundle ID, and generated configuration files.

Use `firebase-auth-basics` for the actual Phone Auth flow. The expected process is:

```text
Phone number
    → Firebase sends OTP
    → Verification ID is retained
    → User enters six-digit code
    → Firebase credential is created
    → User is signed in
    → Auth state redirects to Browse
```

Use `firebase-basics` to understand how the authenticated user connects to later Firestore documents such as `users/{uid}`.

### Phase 4 — Firestore catalog and Browse

Use `firebase-basics` and `firebase-project-setup` to configure Firestore and understand the project environment. The repository should own Firestore access, while screens should read data through providers.

A separate Firestore-specific skill was not visible in the project’s current skill list. If the repository adds one later, it would be useful for collections, queries, security rules, indexes, and emulator testing.

### Phase 5 — Restaurant menu and cart

The existing Firebase skills are only indirectly useful. Cart state is mainly a Flutter and Riverpod concern. Use Firebase guidance only when menu items or restaurant data are connected to Firestore.

No extra GitHub skill is required for the first cart implementation. A focused pricing model and Riverpod notifier are more important than adding another external skill.

### Phase 6 — Address, checkout, and order creation

Use `firebase-basics` for Firestore document design and security concepts. Use `firebase-project-setup` if additional Firebase products or environment configuration are introduced.

A payment integration skill should not be added until a payment provider is selected. For the first demonstration, use cash on delivery or a test payment state and keep real payment handling out of the MVP.

### Phase 7 — Location, notifications, and profile

The existing skill list does not show a dedicated location or Firebase Cloud Messaging skill. The Firebase project setup skill may still help with product configuration, but location permissions and FCM implementation will require official Flutter and Firebase documentation or a dedicated, reviewed skill.

### Phase 8 — Testing, monitoring, and deployment

Use `firebase-crashlytics` for crash reporting and production diagnostics after the core flow is stable. Use `firebase-app-hosting-basics` only if a web dashboard, admin portal, or Firebase-hosted web surface is added later.

Use `xcode-project` when building and signing the iOS version. It is not needed for Android-only development.

---

## 3. Priority ranking

| Priority | Skill | Decision |
|---:|---|---|
| 1 | `firebase-auth-basics` | Use during Phase 3; directly relevant to phone OTP login |
| 2 | `firebase-project-setup` | Use during Firebase connection and platform configuration |
| 3 | `firebase-basics` | Use as the general Firebase reference across setup and Firestore phases |
| 4 | `firebase-crashlytics` | Add after the main user flow works |
| 5 | `xcode-project` | Use only when configuring iOS |
| 6 | `firebase-app-hosting-basics` | Optional; not needed for the mobile MVP |
| 7 | `firebase-ai-logic-basics` | Not needed unless AI recommendations or an assistant is added |
| 8 | `extension-to-functions-codebase` | Use only for a clearly defined codebase integration |

---

## 4. Skills that would be useful additions

The project would benefit from additional reviewed guidance for the following areas, but these should be added only if a trustworthy source is found and the instructions fit the existing project:

| Potential skill | Why it would help |
|---|---|
| Flutter Material 3 design system | Establish a consistent visual language and reusable theme tokens |
| Flutter Riverpod architecture | Define providers, notifiers, repository boundaries, and testable state |
| go_router navigation | Build auth redirects, route parameters, and notification deep links |
| Firestore data modeling and security rules | Protect user data and keep restaurant/order queries maintainable |
| Firebase Cloud Messaging | Register tokens, show foreground notifications, and handle deep links |
| Flutter responsive UI testing | Verify layouts across phone sizes and prevent overflow issues |
| Flutter accessibility | Improve semantics, contrast, focus, touch targets, and screen-reader behavior |
| Flutter testing | Add unit, widget, repository, and integration test patterns |

These are useful topic areas, not automatic recommendations to download random repositories. Any external skill should be reviewed for maintenance, license, security, and whether its instructions are compatible with the project.

---

## 5. Safety and quality rules for GitHub skills

Do not clone or execute an unknown GitHub repository only because it advertises itself as an agent skill. Read its README, license, recent commit activity, issue history, installation scripts, and file changes first. A skill should provide instructions and reusable references; it should not require exposing Firebase credentials or committing service-account private keys.

Do not copy a complete UI template into MealMate without checking its license and asset rights. Code may be open source while food photographs, logos, fonts, illustrations, or design files have separate restrictions.

Do not allow a skill to override the project’s architecture without a clear reason. MealMate’s intended structure remains feature-first Flutter with Riverpod, go_router, Firebase repositories, and a custom visual system.

---

## 6. Current recommendation

For the next implementation step, use only these three existing skills:

```text
firebase-basics
firebase-project-setup
firebase-auth-basics
```

Do not use the AI, App Hosting, Crashlytics, or Xcode skills yet unless the corresponding phase requires them. Do not add a large external GitHub UI skill before the visual direction is approved. The UI should be based on Flutter Material 3 with MealMate-specific components, while Firebase Auth should be implemented using the dedicated authentication guidance.

---

## 7. Practical order of use

```text
Phase 1:
  Flutter structure and design system

Phase 2:
  UI screens with local mock data

Phase 3:
  firebase-project-setup
      ↓
  firebase-basics
      ↓
  firebase-auth-basics

Phase 4:
  firebase-basics for Firestore and security rules

Phase 7:
  Firebase Cloud Messaging guidance if notifications are enabled

Phase 8:
  firebase-crashlytics and xcode-project when required
```

## Final conclusion

Yes, the project already contains several useful Firebase and codebase skills. The most important ones are `firebase-project-setup`, `firebase-basics`, and `firebase-auth-basics`. They are sufficient for the immediate Firebase setup and phone-login milestone. The other skills should remain available but unused until their roadmap phase begins.
