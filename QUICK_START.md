# Nearby Explorer - Quick Start Guide

## 🚀 Get Started in 5 Minutes

### 1. Install Dependencies
```bash
cd /Users/arminsmacbook/Documents/Project/Nearby
flutter pub get
```

### 2. Configure Google Maps (Required for Map View)
Edit `android/app/src/main/AndroidManifest.xml` and replace:
```xml
android:value="YOUR_GOOGLE_MAPS_API_KEY_HERE"
```
with your actual Google Maps API key from [Google Cloud Console](https://console.cloud.google.com/).

### 3. Run the App
```bash
flutter run
```

### 4. Test Login
- **Phone Number**: Enter any 11-digit number starting with `09`
  - Example: `09123456789`
- **OTP Code**: Enter `1234`

### 5. Explore
- Toggle between Map and List views
- Filter by category (Cinema, Cafe, Restaurant, Park, Viewpoint, Other)
- Click on any POI to see details
- Use navigation button to open Google Maps

## 📱 Features Overview

| Feature | Description |
|---------|-------------|
| **Authentication** | Mock phone + OTP (1234) |
| **POIs** | 15 locations in Tehran |
| **Categories** | 6 types with filters |
| **Views** | Map & List toggle |
| **AI Score** | Mock personalization |
| **Language** | Persian (RTL) |
| **Navigation** | Google Maps integration |

## 🔑 Mock Credentials

```
Phone: 09123456789 (or any 11-digit starting with 09)
OTP:   1234
```

## 📍 Mock Location

If location is unavailable:
- **City**: Tehran, Iran
- **Coordinates**: 35.6892, 51.3890

## 🛠️ Troubleshooting

**Can't see map?**
→ Add Google Maps API key in AndroidManifest.xml

**Location not working?**
→ Grant location permission when prompted
→ App will fallback to Tehran location

**Build errors?**
```bash
flutter clean
flutter pub get
flutter run
```

## 📂 Key Files

| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry point |
| `lib/services/mock_data.dart` | 15 POI definitions |
| `lib/constants/app_strings.dart` | Persian UI text |
| `lib/bloc/auth/` | Authentication logic |
| `lib/bloc/poi/` | POI data management |

## 🎯 Next Steps

1. ✅ Get app running
2. ✅ Test authentication flow
3. ✅ Explore POI list and map
4. ✅ Test category filters
5. ✅ View POI details
6. ✅ Try navigation

## 📚 Documentation

- **Full Setup**: See `README_SETUP.md`
- **Implementation Details**: See `IMPLEMENTATION_SUMMARY.md`
- **Development Guide**: See `CLAUDE.md`

---

**Need Help?** Check the detailed documentation files or run `flutter doctor` to diagnose issues.
