# هواشناسی 🌤️ | HavaShenasi

اپلیکیشن اندروید هواشناسی دوزبانه (فارسی/انگلیسی) با رابط شیشه‌ای، تاریخ شمسی، پیش‌بینی ساعتی و ۷ روزه، کیفیت هوا، ویجت صفحه اصلی، اعلان‌های اختیاری و پشتیبانی آفلاین.

A bilingual Persian/English Android weather app with a glassmorphism UI, RTL/LTR support, Jalali dates, hourly and 7-day forecasts, air quality, a home screen widget, optional alerts, and offline caching.

[![Android APK](https://img.shields.io/badge/Android-APK%20Download-0e7c7b?logo=android&logoColor=white)](https://github.com/rmombeni/weather-dashboard-fa/releases/latest)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-8a7bff.svg)](LICENSE)

## 📱 دانلود | Download

آخرین نسخه: **2.4.0** — **[صفحه Releases](https://github.com/rmombeni/weather-dashboard-fa/releases/latest)**

| معماری | مناسب برای | فایل |
|---|---|---|
| `arm64-v8a` | اکثر گوشی‌های اندرویدی (۶۴ بیتی) | [`app-arm64-v8a-release.apk`](https://github.com/rmombeni/weather-dashboard-fa/releases/latest/download/app-arm64-v8a-release.apk) |
| `armeabi-v7a` | گوشی‌های ۳۲ بیتی قدیمی‌تر | [`app-armeabi-v7a-release.apk`](https://github.com/rmombeni/weather-dashboard-fa/releases/latest/download/app-armeabi-v7a-release.apk) |
| `x86_64` | شبیه‌سازها | [`app-x86_64-release.apk`](https://github.com/rmombeni/weather-dashboard-fa/releases/latest/download/app-x86_64-release.apk) |

> برای نصب روی گوشی، فایل `arm64-v8a` را انتخاب کنید. حداقل اندروید ۷.۰ (API 24) و هدف API 35 است.

## ✨ امکانات | Features

- 🎨 رابط شیشه‌ای بنفش با پس‌زمینه متحرک، کارت‌های گرد و ناوبری شناور
- 🌐 دوزبانه فارسی/انگلیسی با چیدمان خودکار RTL/LTR و فونت **وزیرمتن**
- 🌗 تم روشن، تیره، هماهنگ با گوشی، Material You در اندروید ۱۲+ و هماهنگی با طلوع/غروب خورشید
- 📅 تاریخ شمسی/میلادی، اعداد فارسی/لاتین و ساعت ۲۴/۱۲ ساعته
- 🎉 مناسبت‌ها و تعطیلات رسمی شمسی از وب‌سرویس `holidayapi.ir` با کش ماهانه و حالت آفلاین
- 🌡️ وضعیت لحظه‌ای: دما، دمای محسوس، رطوبت، باد، فشار، دید و UV
- 🧩 ویجت صفحه اصلی با دما، وضعیت و خلاصه امروز
- 🔔 اعلان اختیاری هشدارهای مهم با بررسی پس‌زمینه هر ۳ ساعت
- ⏱️ پیش‌بینی ساعتی ۲۴ ساعت آینده و نمودار دما/بارش
- 📆 پیش‌بینی تا ۷ روزه با جزئیات کامل هر روز
- 📊 مقایسه میانگین ۷ روز آینده با ۵ سال گذشته و نمودار روند با زوم/جابه‌جایی
- 🌫️ شاخص کیفیت هوا (AQI اروپایی/آمریکایی) و آلاینده‌ها
- 🌙 طلوع/غروب خورشید، مدت روز، فاز و روشنایی ماه
- 📍 جست‌وجوی دوزبانه شهرها، ذخیره شهرها و موقعیت مکانی فعلی
- 📦 کش هوشمند داده‌ها، نمایش آخرین داده در حالت آفلاین و واحد متریک/امپریال
- 🔄 انتخاب منبع داده: Open-Meteo (ترکیبی، ECMWF، ICON) یا wttr.in
- 🔐 بدون کلید API، بدون حساب کاربری، بدون تبلیغات و بدون ردیابی
- ♿ پشتیبانی از کاهش انیمیشن، اندازه‌های بزرگ‌تر صفحه و صفحه‌های درباره/حریم خصوصی

## 🖼 تصاویر | Screenshots

تصاویر آماده فروشگاه در [`store/screenshots/`](store/screenshots/) قرار می‌گیرند. صفحه معرفی وب: [rmombeni.github.io/weather-dashboard-fa](https://rmombeni.github.io/weather-dashboard-fa/).

## 🧱 ساختار پروژه | Architecture

| مسیر | نقش |
|---|---|
| `app/lib/main.dart` | راه‌اندازی اپ و بارگذاری تنظیمات |
| `app/lib/app.dart` | `MaterialApp`، اسپلش، تم، زبان، ناوبری و چیدمان تبلت |
| `app/lib/app_info.dart` | نام، نسخه، نشانی‌ها و ایمیل پشتیبانی |
| `app/lib/state/` | `AppController`، تنظیمات و `InheritedNotifier` |
| `app/lib/services/weather_api.dart` | Open-Meteo، wttr.in، Geocoding، Nominatim و کش |
| `app/lib/services/native_bridge.dart` | همگام‌سازی ویجت، اعلان و مجوز اعلان با کد اندروید |
| `app/lib/services/occasions_api.dart` | دریافت مناسبت‌های هر ماه از `holidayapi.ir` |
| `app/lib/services/occasions_repository.dart` | ادغام مناسبت‌های API با کاتالوگ محلی و کش ماهانه |
| `app/lib/services/links.dart` | بازکردن پیوندها و ایمیل |
| `app/lib/models/` | مدل‌های مکان، آب‌وهوا، هوا، پیش‌بینی و منابع داده |
| `app/lib/screens/` | خانه، پیش‌بینی، شهرها، اسپلش، درباره و حریم خصوصی |
| `app/lib/widgets/` | کارت‌های شیشه‌ای، نمودارها، هنر آب‌وهوا و شیت تنظیمات |
| `app/lib/l10n/strings.dart` | رشته‌های فارسی/انگلیسی |
| `app/lib/theme/` | پالت رنگ و تم روشن/تیره |
| `app/lib/utils/` | تاریخ جلالی، فرمت اعداد/واحدها، کدهای WMO و ماه |
| `app/android_overrides/` | مانیفست، آیکون‌ها، اسپلش، ویجت، اعلان‌ها و منابع اندروید |
| `app/tool/configure_android.py` | اعمال min/target SDK و امضای انتشار روی پروژه ساخته‌شده |
| `branding/` | مولد لوگو و دارایی‌های برند |
| `store/` | گرافیک و متن فروشگاه |
| `docs/` | صفحه معرفی و سیاست حریم خصوصی (GitHub Pages) |

داده‌ها از این سرویس‌ها دریافت می‌شوند:

- پیش‌بینی Open-Meteo: `https://api.open-meteo.com/v1/forecast`
- آرشیو تاریخی Open-Meteo: `https://archive-api.open-meteo.com/v1/archive`
- پیش‌بینی wttr.in (۳ روزه): `https://wttr.in/{lat},{lon}?format=j1`
- کیفیت هوا: `https://air-quality-api.open-meteo.com/v1/air-quality`
- جست‌وجوی شهر: `https://geocoding-api.open-meteo.com/v1/search`
- ژئوکدینگ معکوس: `https://nominatim.openstreetmap.org/reverse`
- مناسبت‌ها و تعطیلات شمسی: `https://holidayapi.ir/jalali/{year}/{month}/{day}`

تنظیمات و شهرهای ذخیره‌شده با `SharedPreferences` روی دستگاه نگهداری می‌شوند.

## 🚀 اجرا و ساخت | Getting Started

نیازمندی: Flutter SDK (stable)، Android SDK و JDK 17.

```bash
cd app
flutter pub get
flutter run
```

ساخت APK انتشار:

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
```

خروجی‌ها در `app/build/app/outputs/flutter-apk/` ساخته می‌شوند.

### ساخت اندروید از صفر

پوشه `app/android/` عمداً در مخزن نگهداری نمی‌شود. برای ساخت محلی:

```bash
flutter create --platforms=android --org ir.timit --project-name weather_dashboard_fa /tmp/gen
cp -R /tmp/gen/android app/android
cp /tmp/gen/.metadata app/.metadata
cp -R app/android_overrides/. app/android/app/src/main/
python3 app/tool/configure_android.py
```

سپس برای امضای انتشار، فایل `app/android/key.properties` و کی‌استور را مطابق [`docs/SIGNING.md`](docs/SIGNING.md) قرار دهید.

## 🔐 امضای نسخه انتشار | Release Signing

نسخه‌های فروشگاه باید با یک کلید ثابت امضا شوند تا به‌روزرسانی‌ها پذیرفته شوند. راهنمای کامل در [`docs/SIGNING.md`](docs/SIGNING.md) است. خلاصه:

```properties
# app/android/key.properties
storePassword=...
keyPassword=...
keyAlias=release
storeFile=../release.jks
```

کلید و رمزها هرگز نباید در مخزن commit شوند. گردش‌کار GitHub Actions آن‌ها را از Secrets می‌خواند:

- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

## 🤖 CI / CD

گردش‌کار [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml) با هر push روی `main` و تگ‌های `v*`:

1. پروژه اندروید را با Flutter scaffold می‌کند.
2. منابع سفارشی، آیکون‌ها و اسپلش را جایگذاری می‌کند.
3. `minSdk 24` و `targetSdk 35` را تنظیم و امضای انتشار را فعال می‌کند.
4. `flutter analyze` و `flutter test` را اجرا می‌کند.
5. APKهای split-per-ABI را می‌سازد، امضا و targetSdk را بررسی و artifactها را آپلود می‌کند.
6. برای تگ‌ها، Release گیت‌هاب را با APKها و `SHA256SUMS.txt` منتشر می‌کند.

## 🏪 انتشار در بازار و مایکت | Store Publishing

متن کامل فارسی، دسته‌بندی، کلمات کلیدی، مجوزها و چک‌لیست در [`store/store-listing-fa.md`](store/store-listing-fa.md) آمده است.

- نام: **هواشناسی**
- بسته: `ir.timit.weather_dashboard_fa`
- دسته: آب و هوا
- سیاست حریم خصوصی: <https://rmombeni.github.io/weather-dashboard-fa/privacy.html>
- پشتیبانی: <info@timit.ir>
- حداقل اندروید: ۷.۰ (API 24) — هدف: API 35
- مجوزها: اینترنت + موقعیت تقریبی، اعلان و ویجت (اختیاری)
- بدون تبلیغات، بدون خرید درون‌برنامه‌ای، بدون حساب کاربری

## 🌐 نسخه وب قدیمی | Legacy Web Version

نسخه وب PHP/JavaScript قبلی هنوز در ریشه مخزن (`index.php` و `get_weather.php`) باقی مانده است. تمرکز نسخه فعلی روی اپلیکیشن Flutter اندروید است. صفحه معرفی جدید در `docs/index.html` قرار دارد.

## 🙏 Credits

- داده آب‌وهوا و کیفیت هوا: [Open-Meteo](https://open-meteo.com/)
- منبع جایگزین: [wttr.in](https://wttr.in/)
- ژئوکدینگ معکوس: [Nominatim](https://nominatim.org/) / OpenStreetMap
- فونت: [Vazirmatn](https://github.com/rastikerdar/vazirmatn)
- طراحی مرجع: [Weather App UI Design](https://www.figma.com/community/file/1163863467719656118/weather-app-ui-design)

## 🌐 سازنده | Made by

ساخته‌شده توسط **[تایمیت — timit.ir](https://timit.ir/)** — مرجع آموزش وردپرس فارسی و خدمات طراحی سایت، سئو و دیجیتال مارکتینگ. 💙

Built by **[Timit — timit.ir](https://timit.ir/)** — Persian WordPress education, web design, SEO & digital marketing.

## 📄 License

MIT — see [LICENSE](LICENSE).
