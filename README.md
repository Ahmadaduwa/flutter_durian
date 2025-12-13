# RooJai Durian (Durian Leaf AI)

RooJai Durian is a comprehensive mobile application designed to assist durian farmers. It features:
- **Leaf Disease Detection**: AI-powered analysis to identify common durian leaf diseases.
- **Phenology Calendar**: Tracking and prediction of durian growth stages from bloom to harvest.
- **Smart Advisory**: Location-based weather data and care advice.
- **Library**: Encyclopedia of durian diseases and treatments.

## Version
Current Version: **v1.1.1**

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed.
- Android Studio or VS Code configured for Flutter development.
- Android SDK (for Android build) or Xcode (for iOS build - macOS only).

### Installation

1. **Clone the repository:**
   ```bash
   git clone <repository_url>
   cd flutter_durian
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

## Building the App

### Android (APK)
To build a release APK for installation on Android devices:

```bash
flutter build apk --release
```
The output file will be located at: `build/app/outputs/flutter-apk/app-release.apk`

### iOS (IPA)
To build for iOS (requires macOS):
```bash
flutter build ios --release
```

## Icons
The app icon is generated using `flutter_launcher_icons`. If you update `assets/logo.png`, run:
```bash
dart run flutter_launcher_icons
```

## Troubleshooting
- **Build Roots Error (Windows)**: If you encounter "this and base files have different roots", run `flutter clean` and then rebuild. A fix has been applied in `android/build.gradle.kts`.
- **UI Overflow**: Issues with text overflow on smaller screens have been addressed with responsive widgets.

## License
pae_adwaa
