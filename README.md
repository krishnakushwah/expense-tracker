# Expense Tracker Pro

A professional Flutter expense tracker built with a feature-based architecture and BLoC/Cubit state management. The app is structured for maintainability, Firebase integration, portfolio presentation, and future Play Store deployment.

## Highlights

- Feature-based, scalable folder structure
- BLoC architecture using `flutter_bloc`
- Firebase-ready repository layer with anonymous authentication support
- Dynamic custom categories with protected default categories
- Daily and monthly summaries
- Analytics using `fl_chart`
- Reusable widgets and clean separation of concerns
- Local seeded fallback when Firebase is not configured yet

## Tech stack

- Flutter
- `flutter_bloc`
- Firebase Core / Auth / Firestore
- `fl_chart`
- `intl`

## Folder structure

```text
lib/
  app/
  core/
  data/
  domain/
  features/
    categories/
    dashboard/
    expenses/
    home/
  shared/
```

## Firebase setup

1. Create a Firebase project.
2. Add Android and iOS apps in Firebase Console.
3. Run:

```bash
flutterfire configure
```

4. Place generated config files in the project:
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`
5. Enable:
   - Anonymous Authentication or Email/Password Authentication
   - Cloud Firestore
6. Use Firestore rules appropriate for authenticated users before production release.

## Run the project

```bash
flutter pub get
flutter run
```

If Firebase is not configured yet, the app falls back to an in-memory seeded repository so the UI and architecture can still be reviewed locally.

## Production-readiness notes

- Replace anonymous auth with your preferred sign-in flow before release if the product requires user identity.
- Add app icons, splash screen, privacy policy, and release signing before Play Store submission.
- Configure Firestore indexes and security rules for your final user model.
- Add integration tests and repository tests once Firebase setup is available in the target environment.
