# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Nearby Explorer (نزدیکا)** is a Flutter mobile application that provides AI-powered location-based recommendations for nearby Points of Interest (POIs) in Persian (Farsi) with full RTL support. The app features mock authentication, personalized recommendations, dual map/list views, and an AI chatbot for natural language search.

**Package**: `com.nearby.nearby`
**Language**: Persian (Farsi) with RTL layout
**Platforms**: iOS and Android
**Dart SDK**: ^3.8.1

## Development Commands

### Running the App
```bash
# Run on connected device/emulator
flutter run

# Run on specific device
flutter run -d <device-id>

# Run in release mode
flutter run --release

# List available devices
flutter devices
```

### Testing
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/widget_test.dart

# Run tests with coverage
flutter test --coverage
```

### Building
```bash
# Build APK (Android)
flutter build apk

# Build app bundle (Android, for Play Store)
flutter build appbundle

# Build iOS app (requires macOS)
flutter build ios

# Build for release with specific flavor
flutter build apk --release
```

### Code Quality
```bash
# Run static analysis
flutter analyze

# Format all Dart files
dart format .

# Format specific file
dart format lib/main.dart

# Check formatting without applying
dart format --set-exit-if-changed .
```

### Dependencies
```bash
# Get dependencies
flutter pub get

# Update dependencies
flutter pub upgrade

# Check for outdated packages
flutter pub outdated

# Add a new package
flutter pub add <package_name>
```

### Hot Reload & Restart
- Hot reload: `r` (in terminal when app is running, or save file in IDE)
- Hot restart: `R` (full restart, clears state)
- Quit: `q`

## Project Structure

```
lib/
  main.dart                      # Application entry point with splash screen
  bloc/                          # BLoC state management
    auth/                        # Authentication BLoC
    poi/                         # POI data BLoC
    chat/                        # AI chat BLoC
  constants/                     # App-wide constants
    app_colors.dart              # Color palette
    app_strings.dart             # Persian UI strings
    app_theme.dart               # Theme configuration
  models/                        # Data models
    poi.dart                     # Point of Interest model
    poi_category.dart            # Category enum
    user.dart                    # User model
    chat_message.dart            # Chat message model
  services/                      # Business logic & data
    auth_service.dart            # Mock authentication
    poi_service.dart             # POI data & filtering
    ai_chat_service.dart         # AI conversational search
    location_service.dart        # GPS & permissions
    share_service.dart           # Share POIs functionality
    distance_service.dart        # Distance & time calculations
    mock_data.dart               # 15 mock POIs
  ui/screens/                    # App screens
    splash_screen.dart           # Animated splash screen
    phone_auth_screen.dart       # Phone input
    otp_verification_screen.dart # OTP verification
    home_screen.dart             # Main screen with map/list
    profile_screen.dart          # User profile
    ai_chat_screen.dart          # AI chatbot
    poi_detail_screen.dart       # POI details
    write_review_screen.dart     # Review submission
    location_picker_screen.dart  # Manual location selection
  widgets/                       # Reusable UI components
    ai_chat_fab.dart             # Floating AI chat button
    minimal_poi_card.dart        # POI list item
    suggestion_card.dart         # Suggestion cards
    animated_page_route.dart     # Page transitions

android/                         # Android-specific code
ios/                            # iOS-specific code
assets/                         # Images, fonts, animations
```

## Architecture

**State Management**: BLoC pattern (flutter_bloc ^8.1.6)

**Main Components**:

### BLoCs
- `AuthBloc` - Handles authentication flow (login, OTP verification, session)
- `PoiBloc` - Manages POI data, filtering, sorting, and user interactions
- `ChatBloc` - Manages AI chat conversations and message history

### Services (Mock Layer)
- `AuthService` - Mock OTP authentication (OTP: 1234)
- `PoiService` - POI retrieval, filtering, mock AI personalization
- `AiChatService` - Natural language processing and conversational AI
- `LocationService` - Location permissions and current position (fallback: Tehran)
- `ShareService` - Share POIs via system share sheet
- `DistanceService` - Calculate distance and estimated travel time (Haversine formula)
- `MockData` - 15 mock POIs across 6 categories

### Models
- `User` - User profile with phone number, first/last name, and category interactions
- `Poi` - POI data with location, ratings, AI score, Persian content
- `PoiCategory` - Enum for 6 categories (Cinema, Cafe, Restaurant, Park, Viewpoint, Other)
- `PoiReview` - User reviews with rating and comments
- `ChatMessage` - Chat message with text, type (user/AI), and POI suggestions

### Screens
- `SplashScreen` - **NEW!** Animated splash with gradient background, logo animations
- `PhoneAuthScreen` - Phone number input (supports Persian keyboard with PersianNumberFormatter)
- `OtpVerificationScreen` - OTP verification (1234, left-to-right input, supports Persian keyboard)
- `HomeScreen` - Map/List toggle, category filters, POI display, custom AppBar, floating AI chat
- `ProfileScreen` - Modern profile with editable first/last name, stats card, and logout dialog
- `AiChatScreen` - AI conversational search with natural language
- `PoiDetailScreen` - Full POI details with navigation, share, and review functionality
- `WriteReviewScreen` - Write reviews with emoji rating system (1-5) and comment field
- `LocationPickerScreen` - **NEW!** Manual location selection with search, GPS marking, and confirmation

### Key Features

#### 🎨 UI/UX Enhancements
- **Splash Screen**:
  - Animated gradient background (primary → secondary colors)
  - Fade, scale, and slide animations
  - Logo with elastic bounce effect
  - "نزدیکا" branding with tagline "کشف مکان‌های خاص در اطرافت"
  - 3-second display with smooth fade transition
  - Custom Status Bar styling (transparent, light icons)

- **Custom AppBar** (HomeScreen):
  - Logo icon on the right
  - Time-based greeting (صبح بخیر/ظهر بخیر/عصر بخیر/شب بخیر)
  - "امروز کجا می‌ری؟" main text
  - GPS location button (shows if manual location is selected)
  - Profile button on the left
  - Clean, modern design

- **Floating AI Chat Widget**:
  - Bottom-left corner placement (like website chat widgets)
  - Attention-grabbing label: "دنبال چی می‌گردی؟" with sparkle icon
  - Gradient background with shadow effects
  - Custom arrow pointer animation
  - Available on HomeScreen and PoiDetailScreen
  - Positioned above content with Stack layout

- **Location Picker**:
  - Full-screen map with OpenStreetMap
  - **Search functionality**:
    - Persian text support with URL encoding
    - Nominatim API integration
    - Live search (3+ characters)
    - Dropdown results with location icons
    - Iran country filter (countrycodes=ir)
  - **GPS Button**: "علامت‌گذاری موقعیت دقیق من"
    - Marks current location on map (doesn't close screen)
    - Shows success snackbar
    - Animates map to location
  - **Confirm Button**: "تایید نهایی و ذخیره"
    - Only button that closes screen
    - Enabled only when location is selected
  - Draggable marker for fine-tuning
  - Tap-to-select anywhere on map

#### 📍 Location & Distance
- **Distance Display**:
  - Shows distance in meters (<1km) or kilometers
  - Estimated travel time (driving & walking)
  - Time calculation: Walking (5 km/h), Driving (40 km/h)
  - Displayed in POI cards and detail screen
  - Haversine formula for accurate calculations

- **Sharing**:
  - Share individual POIs with details and Google Maps link
  - Share collections of POIs
  - Share current location
  - Uses system share sheet (share_plus package)
  - Persian formatted messages

#### 🤖 AI Chat
- Natural language POI search in Persian
- Intent recognition and keyword extraction
- Smart scoring based on:
  - Category match (50 points)
  - Traditional/Modern preference (20 points)
  - Proximity (30 points)
  - Base AI score (20 points)
  - Rating (5 points)
- Context-aware responses with inline POI cards
- Floating chat button on all major screens

#### 🗺️ Maps & Navigation
- OpenStreetMap with custom colored category markers
- User location marker (primary color circle)
- Map/List view toggle
- Category filtering with visual chips
- Navigation to Google Maps (external app)
- Search bar for location finding

#### 🔐 Authentication
- Mock OTP authentication with session persistence
- Persian keyboard support via PersianNumberFormatter
- Left-to-right OTP input for better UX

#### 📊 User Profile
- Editable first/last name with toggle edit mode
- Activity statistics (total visits, favorite category)
- Modern logout dialog with confirmation
- Gradient avatar and card designs

#### ⭐ Reviews
- Write reviews with 1-5 emoji rating system (😞 بد, 😕 ضعیف, 😐 متوسط, 😊 خوب, 😍 عالی)
- Comment field with RTL support
- Animated rating selection with scale transitions

#### 🎭 Animations & Polish
- Skeleton loading (Shimmer) on initial data load
- Smooth page transitions
- Scale and fade animations
- Elastic bounce effects
- Full RTL support throughout

## Code Style

- Uses `flutter_lints` package (^5.0.0) for recommended lints
- Follows standard Flutter/Dart conventions
- Analysis options configured in `analysis_options.yaml`

## Platform-Specific Notes

**iOS**:
- Requires Xcode and CocoaPods
- Project workspace: `ios/Runner.xcworkspace`
- Location permissions configured in Info.plist (in Persian)

**Android**:
- Uses Kotlin for MainActivity
- Build configuration in Gradle files (`.kts` format)
- Location permissions in AndroidManifest.xml

## Important Configuration

### OpenStreetMap
The app uses **flutter_map** with OpenStreetMap tiles (no API key required):
- Tile server: `https://tile.openstreetmap.org/{z}/{x}/{y}.png`
- Free and open-source
- Custom colored markers based on POI categories
- User location shown with primary color circle

### Nominatim Geocoding
For location search in LocationPickerScreen:
- API: `https://nominatim.openstreetmap.org/search`
- No API key required (free)
- Persian text support via URL encoding
- Country filter: Iran (countrycodes=ir)
- Returns coordinates for search results

### Mock Authentication
- **Test Phone**: Any 11-digit number starting with `09` (e.g., `09123456789`)
- **Test OTP**: `1234`
- Session persists across app restarts

### Mock Location
If location access is unavailable, app uses:
- Latitude: 35.6892
- Longitude: 51.3890 (Tehran, Iran)

## Development Workflow

### Adding New POIs
Edit `lib/services/mock_data.dart` and add to the `pois` list with all required fields in Persian.

### Modifying Categories
1. Update `lib/models/poi_category.dart` enum
2. Add colors in `lib/constants/app_colors.dart`
3. Add Persian names in category extension

### Changing UI Strings
All user-facing strings are in `lib/constants/app_strings.dart` (in Farsi).

### State Management
- Use BLoC events to trigger state changes
- Never modify state directly
- Emit new states from BLoC only

## Common Issues

**Map not displaying**: Check internet connection for OpenStreetMap tiles to load
**Location not working**: Check permissions are granted in device settings
**RTL issues**: App forces RTL globally via Directionality wrapper in main.dart
**Build errors**: Run `flutter clean && flutter pub get` then rebuild
**Persian keyboard not working**: PersianNumberFormatter requires full Hot Restart (R), not just hot reload (r)
**Category filter not working**: Ensure UI uses `state.filteredPois` instead of `state.pois`
**Share not working**: Run `flutter clean && flutter pub get` if plugin exception occurs
**Search not working**: Check URL encoding for Persian text, verify internet connection

## AI Chat Feature

### Usage
Users can access the AI chat from the floating action button in the bottom-left corner of HomeScreen and PoiDetailScreen.

### Example Queries (Persian)
```
"میخوام با همسرم بریم یه جایی غذای سنتی بخوریم"
"یه کافه آروم برای مطالعه می‌خوام"
"دنبال پارکی برای قدم زدن هستم"
"یه جای نزدیک با منظره قشنگ"
```

### How It Works
1. User sends message in Persian
2. AI analyzes keywords and intent
3. Scores POIs based on multiple factors:
   - Category match (50 points)
   - Traditional/Modern preference (20 points)
   - Proximity (30 points)
   - Base AI score (20 points)
   - Rating (5 points)
4. Returns top 5 recommendations with explanations
5. Shows POI cards inline for direct interaction

### Recognized Keywords
- **Categories**: سینما، کافه، رستوران، پارک، دیدنی، etc.
- **Qualities**: سنتی، مدرن، آروم، نزدیک
- **Companions**: همسر، دوست، خانواده
- **Activities**: غذا خوردن، قدم زدن، دیدن منظره

See `AI_CHAT_FEATURE.md` for complete documentation in Persian.

## Utilities

### PersianNumberFormatter
Located in `lib/utils/persian_number_formatter.dart`:
- Converts Persian digits (۰-۹) and Arabic digits (٠-٩) to English (0-9)
- Used in phone number and OTP input fields
- Requires Hot Restart (R) to take effect, not just hot reload (r)

### Time-based Greetings
The app shows different greetings based on time of day in the HomeScreen AppBar:
- 🌅 صبح بخیر (5-12)
- ☀️ ظهر بخیر (12-17)
- 🌆 عصر بخیر (17-20)
- 🌙 شب بخیر (20-5)

Note: Night icon is crescent moon 🌙, not full moon

### Distance Formatting
- Distances < 1km shown in meters: "500 متر"
- Distances >= 1km shown in kilometers: "2.5 کیلومتر"
- Time estimates: "15 دقیقه" or "2 ساعت و 30 دقیقه"

## Recent Updates

### Latest Features (2025)
1. **Splash Screen**:
   - Beautiful animated splash with gradient background
   - Logo animations (fade, scale, elastic bounce)
   - Smooth 3-second intro experience

2. **Enhanced Location Picker**:
   - Full-screen map with search functionality
   - Persian text support in search (Nominatim API)
   - GPS button to mark exact current location
   - Separate confirm button for final selection
   - Clear button labels for better UX

3. **Floating AI Chat Widget**:
   - Repositioned to bottom-left corner
   - Attention-grabbing design with arrow pointer
   - "دنبال چی می‌گردی؟" label text
   - Available on multiple screens
   - Modern website-style chat widget

4. **UI Improvements**:
   - Custom AppBar with logo, greeting, and action buttons
   - Greeting text moved above main text
   - "نزدیک‌ترین‌ها به تو" section title (changed from "پیشنهادهای ویژه")
   - Consistent navigation bar and status bar colors

5. **Share Functionality**:
   - Share individual POIs with Google Maps link
   - Share collections and current location
   - Persian formatted share messages

6. **Distance & Time Calculations**:
   - Haversine formula for accurate distance
   - Estimated travel time (walking/driving)
   - Displayed in cards and detail screens
