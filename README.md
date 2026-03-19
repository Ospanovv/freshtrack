# FreshTrack AI

Premium Flutter + Firebase MVP for cafes and small food businesses.
FreshTrack AI helps owners predict demand, manage inventory, reduce waste, and generate supplier orders.

## Demo Flow (End-to-End)
1. Sign in (Google or Email/Password)
2. Add/Edit/Delete inventory items (Firestore CRUD)
3. Generate forecast recommendations from stored inventory
4. Create supplier order draft from forecast or low-stock inventory
5. Review order details and update order status

## Marking Scheme Coverage

### Authentication
- Google Sign-In: implemented with Firebase Auth (`signInWithPopup` on web, Google Sign-In flow on mobile)
- Email/Password Sign-In: implemented
- Registration email trigger: verification email sent automatically on registration
- Sign out + session persistence: implemented using Firebase auth state stream

### Database
- Firestore is the main database (no local storage for core flow)
- Collections:
  - `users`
  - `inventory`
  - `orders`
  - `forecasts`
- User profile fields stored in Firestore: `uid`, `name`, `email`, `avatar`

### Core Product Flow
- Inventory CRUD is fully implemented
- Forecast recommendations are generated from live inventory fields
  - `quantity`
  - `lowStockThreshold`
  - `dailyUsage`
- Order draft generation is real and persisted to Firestore

### UX & Stability
- Premium SaaS-style UI with consistent FreshTrack branding
- Bottom navigation with 5 tabs:
  - Dashboard
  - Inventory
  - Forecast
  - Orders
  - Insights
- Profile/Settings available from app bar action
- Loading, empty, and error states implemented
- Text constraints and responsive layouts applied (`maxLines`, `ellipsis`, structured cards)
- App icon is custom (`assets/icons/app_icon.png`)

## Tech Stack
- Flutter
- Firebase Core
- Firebase Auth
- Cloud Firestore
- Google Sign-In
- Provider

## Project Structure
```text
lib/
  main.dart
  firebase_options.dart
  src/
    app.dart
    theme/
    mvp/
      models/
      repositories/
      screens/
      services/
      widgets/
assets/
  icons/
```

## Firebase Setup

### 1) Create and connect project
```bash
dart pub global activate flutterfire_cli
firebase login
flutterfire configure --project=<your-project-id> --platforms=android,ios,web
```

### 2) Enable auth providers
Firebase Console -> Authentication -> Sign-in method:
- Enable `Email/Password`
- Enable `Google`
- For Android Google Sign-In:
  - Firebase Console -> Project Settings -> Your Android app: add SHA-1 and SHA-256 fingerprints
  - Google Cloud Console -> APIs & Services -> Credentials: copy the **Web client ID** (`...apps.googleusercontent.com`)

Firebase Console -> Authentication -> Settings -> Authorized domains:
- Add `localhost`
- Add `127.0.0.1`

### 3) Enable Firestore
Firebase Console -> Firestore -> Create database.

Recommended starter rules:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

Production-hardening version (recommended before final demo):
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /inventory/{docId} {
      allow create: if request.auth != null && request.resource.data.uid == request.auth.uid;
      allow read, update, delete: if request.auth != null && resource.data.uid == request.auth.uid;
    }
    match /orders/{docId} {
      allow create: if request.auth != null && request.resource.data.uid == request.auth.uid;
      allow read, update, delete: if request.auth != null && resource.data.uid == request.auth.uid;
    }
    match /forecasts/{docId} {
      allow create: if request.auth != null && request.resource.data.uid == request.auth.uid;
      allow read, update, delete: if request.auth != null && resource.data.uid == request.auth.uid;
    }
  }
}
```

## Run
```bash
flutter pub get
flutter run -d chrome

# Android (required for Google Sign-In on Android)
flutter run -d emulator-5554 \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com
```

## Build APK (Android)
Debug APK:
```bash
flutter build apk --debug
```
Output:
```text
build/app/outputs/flutter-apk/app-debug.apk
```

Release APK:
```bash
flutter build apk --release
```

## GitHub Publication Checklist
1. Ensure Firebase secrets are handled correctly for your target environment
2. Update app ids/package names from default `com.example...`
3. Commit source code + README + screenshots
4. Push to GitHub repo
5. Add short demo video or GIF in README for judges

## Notes
- Main workflow is functional and Firestore-backed (not static mock screens).
- If Google Sign-In popup closes immediately on web, check popup permission in browser and authorized domains in Firebase.
