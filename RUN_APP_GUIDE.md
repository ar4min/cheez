# راهنمای اجرای برنامه Nearby Explorer

## ✅ پیش‌نیازها (تکمیل شده)

- [x] Flutter SDK نصب شده
- [x] Java JDK 17 نصب شده
- [x] Android Emulator در حال اجرا
- [x] JAVA_HOME تنظیم شده در `~/.zshrc`
- [x] NDK version به 27.0.12077973 به‌روزرسانی شده

## 🚀 دستورات اجرا

### روش 1: اجرای ساده (پس از تنظیم JAVA_HOME)

```bash
cd /Users/arminsmacbook/Documents/Project/Nearby
flutter run
```

اگر چند دستگاه دارید، دستگاه را انتخاب کنید یا:

```bash
flutter run -d emulator-5554
```

### روش 2: اجرا با تنظیم Java (اگر PATH تنظیم نشده)

```bash
export JAVA_HOME="/opt/homebrew/opt/openjdk@17"
export PATH="$JAVA_HOME/bin:$PATH"
flutter run -d emulator-5554
```

## 📱 نمایش دستگاه‌های موجود

```bash
flutter devices
```

خروجی مثال:
```
sdk gphone64 arm64 (mobile) • emulator-5554 • android-arm64  • Android 16
macOS (desktop)             • macos         • darwin-arm64   • macOS 14.7.5
Chrome (web)                • chrome        • web-javascript • Google Chrome
```

## ⏱️ زمان Build

- **اولین بار**: 3-5 دقیقه (Gradle dependencies)
- **دفعات بعد**: 30-60 ثانیه
- **Hot Reload**: 1-2 ثانیه

## 🔥 دستورات Hot Reload/Restart

هنگامی که برنامه در حال اجرا است:

- `r` - Hot reload (بدون از دست دادن state)
- `R` - Hot restart (restart کامل، state پاک می‌شود)
- `q` - خروج از برنامه
- `h` - نمایش راهنما

## 🧪 تست قابلیت‌ها

### 1. احراز هویت
- شماره موبایل: `09123456789` (یا هر شماره 11 رقمی با 09)
- کد OTP: `1234`

### 2. صفحه اصلی
- ✅ toggle بین نمای نقشه و لیست
- ✅ فیلتر بر اساس 6 دسته‌بندی
- ✅ مشاهده 15 مکان mock در تهران
- ✅ کلیک روی هر POI برای مشاهده جزئیات

### 3. چت هوشمند AI 🤖
- کلیک روی دکمه **صورتی رنگ** در پایین صفحه
- متن روی دکمه: "گفتگو با دستیار هوشمند"
- آیکون: ⭐ (sparkle)

### نمونه پیام‌ها برای تست:

```
1. "میخوام با همسرم بریم یه جایی غذای سنتی بخوریم"
2. "یه کافه آروم برای مطالعه می‌خوام"
3. "دنبال پارکی برای قدم زدن هستم"
4. "یه جای نزدیک با منظره قشنگ"
5. "سینما نزدیک"
6. "رستوران مدرن"
```

پاسخ AI شامل:
- توضیح ویژگی‌های مکان
- فاصله دقیق از کاربر
- ساعات کاری
- امتیاز و رتبه
- کارت‌های POI قابل کلیک

## 🛠️ عیب‌یابی

### مشکل: "Unable to locate a Java Runtime"

**راه‌حل:**
```bash
export JAVA_HOME="/opt/homebrew/opt/openjdk@17"
export PATH="$JAVA_HOME/bin:$PATH"
flutter run
```

یا به صورت دائمی:
```bash
echo 'export JAVA_HOME="/opt/homebrew/opt/openjdk@17"' >> ~/.zshrc
echo 'export PATH="$JAVA_HOME/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### مشکل: "Android NDK version mismatch"

✅ حل شده! NDK به نسخه 27.0.12077973 به‌روز شده در:
`android/app/build.gradle.kts`

### مشکل: نقشه نمایش داده نمی‌شود

**راه‌حل:** کلید Google Maps API را اضافه کنید:
```
android/app/src/main/AndroidManifest.xml
```

خط 39-41:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_ACTUAL_GOOGLE_MAPS_API_KEY"/>
```

### مشکل: Build خیلی طولانی است

**راه‌حل 1:** پاک کردن cache
```bash
flutter clean
flutter pub get
flutter run
```

**راه‌حل 2:** Gradle daemon
```bash
cd android
./gradlew --stop
cd ..
flutter run
```

## 📊 ساختار برنامه

```
29 فایل Dart
4,400+ خطوط کد

lib/
├── main.dart                 # ورودی برنامه با RTL
├── bloc/                     # مدیریت state
│   ├── auth/                 # احراز هویت
│   ├── chat/                 # چت AI (جدید)
│   └── poi/                  # POI ها
├── models/                   # مدل‌های داده
├── services/                 # سرویس‌های mock
│   └── ai_chat_service.dart  # پردازش NLP (جدید)
├── ui/
│   ├── screens/
│   │   ├── phone_auth_screen.dart
│   │   ├── otp_verification_screen.dart
│   │   ├── home_screen.dart
│   │   ├── ai_chat_screen.dart       # چت (جدید)
│   │   └── poi_detail_screen.dart
│   └── widgets/
└── constants/
```

## 🎯 ویژگی‌های پیاده‌سازی شده

### قابلیت‌های اصلی
- ✅ احراز هویت با OTP (mock)
- ✅ نقشه Google Maps با markers
- ✅ لیست POI ها
- ✅ فیلتر دسته‌بندی
- ✅ جزئیات POI
- ✅ مسیریابی Google Maps
- ✅ **چت هوشمند AI با NLP فارسی** (جدید)

### ویژگی‌های چت AI
- ✅ پردازش زبان طبیعی فارسی
- ✅ تشخیص 50+ کلمه کلیدی
- ✅ 6 دسته‌بندی POI
- ✅ امتیازدهی هوشمند
- ✅ پاسخ‌های شخصی‌سازی شده
- ✅ نمایش POI cards در چت
- ✅ UI زیبا با حباب‌های پیام RTL

### پشتیبانی RTL
- ✅ تمام متن‌ها به فارسی
- ✅ layout کاملاً RTL
- ✅ font مناسب فارسی

## 📖 مستندات

- `README_SETUP.md` - راهنمای نصب و پیکربندی
- `AI_CHAT_FEATURE.md` - مستندات کامل چت AI به فارسی
- `IMPLEMENTATION_SUMMARY.md` - خلاصه پیاده‌سازی
- `PROJECT_OVERVIEW.md` - نمای کلی پروژه
- `CLAUDE.md` - راهنمای توسعه
- `RUN_APP_GUIDE.md` - این فایل

## 🚦 وضعیت Build فعلی

```
✅ Java JDK 17 نصب شده
✅ NDK به نسخه 27.0.12077973 به‌روز شده
✅ Dependencies نصب شده
🔄 Gradle در حال build (اولین بار)
⏳ زمان تقریبی باقیمانده: 2-4 دقیقه
```

پس از تکمیل build، برنامه به صورت خودکار روی emulator اجرا می‌شود!

## 📞 نکات مهم

1. **اولین اجرا**: صبور باشید! Build اولیه زمان‌بر است
2. **Hot Reload**: از `r` برای تغییرات سریع استفاده کنید
3. **Mock Data**: همه داده‌ها mock هستند و نیازی به اینترنت ندارند
4. **موقعیت**: اگر GPS موجود نباشد، از موقعیت تهران استفاده می‌شود
5. **چت AI**: کاملاً آفلاین و بر اساس الگوریتم‌های محلی

## 🎉 بعد از اجرا

برنامه شامل موارد زیر است:
- 📱 4 صفحه اصلی
- 🤖 سیستم چت هوشمند
- 🗺️ نقشه تعاملی
- 📍 15 POI در تهران
- 🎨 طراحی Material 3
- 🔄 RTL کامل فارسی

**تست کنید و لذت ببرید!** 🎊
