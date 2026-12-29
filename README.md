# Lumen — HD Wallpapers & Photography

A Flutter mobile app for browsing high-quality curated photos, searching by topic and filters, previewing images as wallpapers, saving downloads to the gallery, and organizing favorites into collections — powered by Firebase and the Pixabay API.

## Features
- **Splash & Onboarding:** Animated intro and first-time walkthrough
- **Authentication:** Email/Password sign-up & login, password reset, and Google Sign-In via Firebase Auth
- **Home & Categories:** Curated photos in a staggered grid with category browsing (nature, city, abstract, space, etc.)
- **Search:** Keyword search with color and orientation filters
- **Photo Details:** Photographer attribution, resolution, and metadata
- **Wallpaper Preview:** Full-screen preview with clock overlay
- **Download:** Choose quality and save directly to the device gallery
- **Favorites & Collections:** Real-time synced liked photos and custom collections in Cloud Firestore
- **Profile & Settings:** Profile info, theme (Light/Dark), language, download quality, and logout

## Tech Stack
- **Flutter** & **Dart**
- **Firebase Auth** (Email/Password & Google Sign-In)
- **Cloud Firestore** (Favorites & Collections)
- **Pixabay API** *(used as a free, instant-key alternative while Pexels API key issuance is paused)*
- Key packages: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_remote_config`, `google_sign_in`, `dio`, `flutter_staggered_grid_view`, `cached_network_image`, `gal`, `photo_view`, `shared_preferences`

## Firestore Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, create, update: if request.auth != null
                                  && request.auth.uid == userId;
      allow delete: if false;

      match /favorites/{favoriteId} {
        allow read, write: if request.auth != null
                           && request.auth.uid == userId;
      }

      match /collections/{collectionId} {
        allow read, write: if request.auth != null
                           && request.auth.uid == userId;
      }
    }
  }
}
```

## Getting Started
1. Clone the repository and run:
   ```bash
   flutter pub get
   ```
2. Connect your own Firebase project using `flutterfire configure` and place `google-services.json` inside `android/app/`.
3. Add your Pixabay API key in `lib/services/pexels_service.dart`.
4. Run the app:
   ```bash
   flutter run
   ```
5. Build a release APK:
   ```bash
   flutter build apk --release
   ```

## Deliverables
- Release APK: `Lumen-app-release.apk`
- Firestore Security Rules: `firestore.rules`
- Screenshots & short demo video