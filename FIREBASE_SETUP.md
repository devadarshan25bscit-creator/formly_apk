# Firebase Setup Guide for Formly

Formly includes full **Firebase Authentication** (`firebase_auth`) and **Cloud Firestore** (`cloud_firestore`) integration with an automatic **offline-first local fallback** so the app runs cleanly before credentials are added.

## 1. Create a Firebase Project
1. Open the [Firebase Console](https://console.firebase.google.com/) and create a project (e.g., `formly-app`).
2. Under **Build → Authentication → Sign-in method**, enable:
   - **Email/Password**
   - **Anonymous** (for Guest Access accounts)
3. Under **Build → Firestore Database**, create a database and deploy [firestore.rules](firestore.rules).

## 2. Generate `lib/firebase_options.dart`
Run the FlutterFire CLI from the project root:

```powershell
dart pub global activate flutterfire_cli
flutterfire configure
```

Select **Android** and **Web** when prompted. This creates:
- `lib/firebase_options.dart`
- `android/app/google-services.json`

## 3. Enable Live Initialization in `lib/main.dart`
Uncomment the `firebase_options.dart` import and pass `DefaultFirebaseOptions.currentPlatform` to `FirebaseBootstrap.initialize(...)`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

await FirebaseBootstrap.initialize(
  initializer: () => Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ),
);
```

## 4. What Synchronizes Automatically
Once connected, Formly stores per-user documents under `users/{uid}`:
- `users/{uid}` — user profile (`fullName`, `email`, `isGuest`, `updatedAt`)
- `users/{uid}/sync/progress` — saved guide bookmarks & collections, document checklist progress, interactive guide step tracking, and MCQ quiz best scores.

Every user can only access their own records as enforced by `firestore.rules`.
