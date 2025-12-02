# Nearby Explorer - Setup Guide

## Overview
Nearby Explorer is a Flutter mobile application that provides AI-powered location-based recommendations for nearby Points of Interest (POIs) in Persian (Farsi) with full RTL support.

## Features Implemented
✅ Mobile Number Authentication with OTP (Mock)
✅ RTL Support with Persian Language
✅ Location-based POI Recommendations
✅ Map View with Google Maps
✅ List View for POIs
✅ Category Filtering (Cinema, Cafe, Restaurant, Park, Viewpoint, Other)
✅ Mock AI Personalization based on user interactions
✅ Detailed POI Information Screen
✅ Navigation Integration
✅ Session Persistence

## Prerequisites
- Flutter SDK ^3.8.1
- Dart SDK ^3.8.1
- Android Studio / Xcode (for running on emulators)
- Google Maps API Key (for map functionality)

## Installation

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Configure Google Maps API Key

#### For Android:
1. Get a Google Maps API key from [Google Cloud Console](https://console.cloud.google.com/)
2. Open `android/app/src/main/AndroidManifest.xml`
3. Replace `YOUR_GOOGLE_MAPS_API_KEY_HERE` with your actual API key

#### For iOS:
1. Open `ios/Runner/AppDelegate.swift`
2. Add your Google Maps API key (if needed for iOS specific configuration)

### 3. Run the App

```bash
# List available devices
flutter devices

# Run on connected device/emulator
flutter run

# Run in release mode
flutter run --release
```

## Mock Authentication

The app uses mock authentication for testing:
- **OTP Code**: `1234`
- Enter any valid Iranian mobile number (starting with 09, 11 digits)
- Use OTP `1234` to verify

## Mock Location

If location permission is denied or unavailable, the app uses Tehran, Iran as the mock location:
- Latitude: 35.6892
- Longitude: 51.3890

## App Architecture

### State Management
- **BLoC Pattern** (flutter_bloc) for state management
- AuthBloc: Handles authentication flow
- PoiBloc: Manages POI data and user interactions

### Directory Structure
```
lib/
├── bloc/                 # BLoC state management
│   ├── auth/            # Authentication BLoC
│   └── poi/             # POI BLoC
├── constants/           # App constants (colors, strings)
├── models/              # Data models (User, POI, Category)
├── services/            # Services (Auth, Location, POI)
│   └── mock_data.dart   # Mock POI data
├── ui/
│   ├── screens/         # App screens
│   └── widgets/         # Reusable widgets
└── main.dart            # App entry point
```

### Mock Data
15 mock POIs across 6 categories in Tehran area:
- 2 Cinemas
- 3 Cafes
- 2 Restaurants
- 2 Parks
- 3 Viewpoints
- 3 Other (Museums, Bazaar, Palace)

## Key Features

### Authentication Flow
1. Phone number input screen (RTL)
2. OTP verification screen
3. Session persistence across app restarts

### Home Screen
- Toggle between Map View and List View
- Category filter chips
- Real-time POI filtering
- Pull-to-refresh

### POI Details
- Full POI information
- Rating and AI score display
- Distance calculation
- Navigation button (opens Google Maps)
- Phone contact (if available)

### AI Personalization (Mock)
- Tracks user interactions with POI categories
- Boosts AI scores for preferred categories
- Personalized sorting of results

## Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Analyze code
flutter analyze
```

## Building

### Android APK
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## Troubleshooting

### Map not showing
- Ensure Google Maps API key is configured
- Check internet connection
- Verify location permissions are granted

### Location not working
- Grant location permissions when prompted
- Enable location services on device
- App will fall back to mock location (Tehran) if unavailable

### Persian text not displaying correctly
- The app enforces RTL direction globally
- System font is used for Persian text
- All strings are in Farsi in `app_strings.dart`

## Future Enhancements

- Real API integration
- Real-time AI recommendations
- User preferences and favorites
- Push notifications
- Social sharing
- Reviews and ratings
- Photo uploads
- Offline mode

## License

This is a prototype application for demonstration purposes.
