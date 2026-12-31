# Attirra

Attirra is a Flutter app for organizing wedding plans, building celebration
looks, exploring attire and cultural traditions, and tracking visits and
planning progress. The application is designed for local, on-device use and
does not require a cloud account or backend.

## APPLICATION

- **Product name:** Attirra
- **Flutter package name:** `rainwater_calculator`
- **Current version:** `1.0.0+1`
- **Platforms:** Android and Web (Chrome)

The Android launcher label is currently `rainwater_calculator`; the in-app
branding is Attirra.

## APPLICATION ID

`com.example.rainwater_calculator`

This is the Android `applicationId` configured in
`android/app/build.gradle.kts`. It is still the default example identifier;
choose a unique organization-controlled ID before publishing to an app store.

## APPLICATION FEATURES

- **Home dashboard:** checklist progress, planning completion statistics, and
  shortcuts to app sections.
- **Explore:** searchable attire and tradition guide, regional filters, and
  saved bookmarks.
- **Activities:** multiple-choice quizzes with feedback and scoring, matching
  activities, and memory games.
- **Visit list:** save boutiques, designers, fittings, appointment details,
  status, favorites, and checklist items.
- **Wedding planner:** record the date, culture, role, attire, colour palette,
  events, budget, and planning milestones.
- **Outfit builder:** compose an outfit from attire, jewellery, footwear, and
  accessories; browse and favourite colour palettes.
- **Lookbook:** browse and save outfit inspiration.
- **Profile:** view favourites, completion statistics, and achievements.
- **Settings:** change the app theme, view the current English language
  setting and local-data information, and sign out.
- **Results and progress:** review quiz answers, scores, percentages, levels,
  and overall completion statistics.
- **Responsive interface:** floating bottom navigation for Home, Explore,
  Visit, Planner, and Profile; animated loading, empty, error, and success
  feedback states.

Some sections, including Activities and Lookbook, are opened from Home rather
than being separate bottom-navigation destinations.

## END USERS

- Couples organizing wedding plans and celebration outfits.
- Family members and guests preparing for wedding events.
- People researching attire and traditions or managing vendor visits,
  appointments, and planning checklists.

## TECHNICAL FLOWS

1. **Startup and session restoration:** the app loads the saved theme and
   checks the local remember-me preference. A remembered local profile can
   resume the app on the same device.
2. **Account creation and sign-in:** profiles are stored locally. Passwords
   are stored as salted SHA-256 hashes; the app does not send credentials to a
   server.
3. **Navigation:** the main shell keeps Home, Explore, Visit, Planner, and
   Profile as bottom-navigation destinations. Activities, Lookbook, Outfit
   Builder, and Settings are opened from their relevant entry points.
4. **Planning and progress:** screen actions update local services. The
   dashboard derives statistics from saved plans, milestones, visits,
   checklist entries, favourite palettes, bookmarks, and completed dashboard
   tasks.
5. **Persistence:** local services serialize app data and store it with
   `shared_preferences`. Signing out clears the remembered session; it does
   not delete the other locally stored planning data.
6. **Feedback:** data-driven screens provide loading, empty, error, and
   success states. Retry actions are available where a load can be retried.

This is a local demo, not a cloud-backed account system. Local storage is not
synced across devices and is not a substitute for production authentication or
secure server-side data storage.

## TECHNOLOGY STACK

- **Flutter / Dart** for the Android and web user interfaces.
- **Material UI** (`material_ui`) for widgets and Material components.
- **Shared Preferences** for local profile, session preference, theme, plans,
  outfit, visits, bookmarks, and progress data.
- **Crypto** for salted password hashing in the local demo authentication
  flow.
- **Image Picker** for selecting an optional profile photo.
- **Flutter Test** and `flutter_lints` for widget tests and static analysis.
- **Android Gradle Plugin / Kotlin** for the Android build; the app module
  targets Java and Kotlin 17.

## INSTALLATION AND EXECUTION INSTRUCTIONS

### Prerequisites

- Flutter SDK with a Dart SDK satisfying the constraint in `pubspec.yaml`
  (`^3.14.3`).
- Android Studio or Android SDK command-line tools for Android builds.
- JDK 17 for the Android build.
- Google Chrome for running the web app.

Check the environment and resolve dependencies from the project root:

```powershell
flutter doctor -v
flutter pub get
```

Run on a connected Android device or emulator:

```powershell
flutter devices
flutter run -d <device-id>
```

Run in Chrome:

```powershell
flutter run -d chrome
```

Run static analysis and tests:

```powershell
flutter analyze
flutter test
```

## APK BUILD AND USAGE INSTRUCTIONS

Build the Android release APK from the project root:

```powershell
flutter build apk --release
```

If the Android plugin build fails while closing Kotlin incremental caches,
the release Gradle task can be run with Kotlin incremental compilation
disabled:

```powershell
Set-Location android
.\gradlew.bat --no-daemon :app:assembleRelease --project-prop=kotlin.incremental=false
Set-Location ..
```

The expected output is:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Confirm the file exists in PowerShell:

```powershell
Test-Path .\build\app\outputs\flutter-apk\app-release.apk
```

Install on a connected device with Android Debug Bridge (ADB):

```powershell
adb install -r .\build\app\outputs\flutter-apk\app-release.apk
```

Alternatively, copy the APK to an Android device and open it to install. The
device may require allowing installs from that source.

The current release build configuration uses the Android debug signing
configuration. It is suitable for local verification and testing, but is not
a production Play Store signing setup. Configure a private release keystore
and signing configuration before publishing. Do not commit keystore files,
passwords, or signing credentials.

For separate APKs by CPU architecture, use:

```powershell
flutter build apk --release --split-per-abi
```

These are installed only on matching Android ABIs.
