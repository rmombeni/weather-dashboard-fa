# آب و هوا 🌤️ | Persian Weather App

اپلیکیشن اندروید آب‌وهوای دوزبانه (فارسی/انگلیسی) با طراحی شیشه‌ای الهام‌گرفته از Figma، تم روشن/تیره، تاریخ شمسی، انتخاب منبع داده و پیش‌بینی تا ۷ روزه.

A bilingual Persian/English Android weather app with a glassmorphism UI, RTL/LTR support, Jalali dates, light/dark themes, selectable weather sources, and up to 7-day forecasts.

[![Android APK](https://img.shields.io/badge/Android-APK%20Download-0e7c7b?logo=android&logoColor=white)](https://github.com/rmombeni/weather-dashboard-fa/releases/latest)

## 📱 دانلود اپلیکیشن اندروید | Android APK

آخرین نسخه: **[v2.1.0](https://github.com/rmombeni/weather-dashboard-fa/releases/latest)**

| معماری | مناسب برای | حجم | دانلود |
|---|---|---|---|
| `arm64-v8a` | اکثر گوشی‌های اندرویدی | ۱۸ MB | [دانلود APK](https://github.com/rmombeni/weather-dashboard-fa/releases/download/v2.1.0/app-arm64-v8a-release.apk) |
| `armeabi-v7a` | گوشی‌های ۳۲ بیتی قدیمی‌تر | ۱۵ MB | [دانلود APK](https://github.com/rmombeni/weather-dashboard-fa/releases/download/v2.1.0/app-armeabi-v7a-release.apk) |
| `x86_64` | شبیه‌سازها | ۱۹ MB | [دانلود APK](https://github.com/rmombeni/weather-dashboard-fa/releases/download/v2.1.0/app-x86_64-release.apk) |

[مشاهده همه نسخه‌ها در صفحه Releases](https://github.com/rmombeni/weather-dashboard-fa/releases)

> نسخه اندروید با Flutter ساخته شده و سورس آن در پوشه [`app/`](app/) قرار دارد.

## ✨ امکانات | Features

- 🎨 رابط شیشه‌ای بنفش با پس‌زمینه متحرک، کارت‌های گرد و ناوبری شناور
- 🌐 دوزبانه فارسی/انگلیسی با چیدمان خودکار RTL/LTR و فونت **وزیرمتن**
- 🌗 تم روشن، تیره و هماهنگ با گوشی + ذخیره انتخاب کاربر
- 📅 تاریخ شمسی/میلادی، اعداد فارسی/لاتین و ساعت ۲۴/۱۲ ساعته
- 🌡️ وضعیت لحظه‌ای: دما، دمای محسوس، رطوبت، باد، فشار، دید و UV
- ⏱️ پیش‌بینی ساعتی ۲۴ ساعت آینده و نمودار دما/بارش
- 📆 پیش‌بینی تا ۷ روزه با جزئیات کامل هر روز
- 🌫️ شاخص کیفیت هوا (AQI اروپایی/آمریکایی) و آلاینده‌ها
- 🌙 طلوع/غروب خورشید، مدت روز، فاز و روشنایی ماه
- 📍 جست‌وجوی دوزبانه شهرها، ذخیره شهرها و موقعیت مکانی فعلی
- 📦 کش هوشمند داده‌ها، نمایش آخرین داده در حالت آفلاین و واحد متریک/امپریال
- 🔄 انتخاب منبع داده: Open-Meteo (ترکیبی، ECMWF، ICON) یا wttr.in
- 🔐 بدون کلید API؛ داده‌ها از Open-Meteo و wttr.in دریافت می‌شوند

## 🧱 ساختار پروژه | Architecture

| مسیر | نقش |
|---|---|
| `app/lib/main.dart` | راه‌اندازی اپ، بارگذاری تنظیمات و شروع دریافت داده |
| `app/lib/app.dart` | `MaterialApp`، تم، زبان، ناوبری پایین و اسکلت اصلی |
| `app/lib/state/` | `AppController`، تنظیمات و `InheritedNotifier` |
| `app/lib/services/weather_api.dart` | Open-Meteo، wttr.in، Geocoding، Nominatim و کش |
| `app/lib/models/` | مدل‌های مکان، آب‌وهوا، هوا، پیش‌بینی و منابع داده |
| `app/lib/screens/` | خانه، پیش‌بینی ۷ روزه و شهرها |
| `app/lib/widgets/` | کارت‌های شیشه‌ای، نمودارها، هنر آب‌وهوا و شیت‌ها |
| `app/lib/l10n/strings.dart` | رشته‌های فارسی/انگلیسی |
| `app/lib/theme/` | پالت رنگ و تم روشن/تیره |
| `app/lib/utils/` | تاریخ جلالی، فرمت اعداد/واحدها، کدهای WMO و ماه |

داده‌ها از این سرویس‌ها دریافت می‌شوند:

- پیش‌بینی Open-Meteo: `https://api.open-meteo.com/v1/forecast`
- پیش‌بینی wttr.in (۳ روزه): `https://wttr.in/{lat},{lon}?format=j1`
- کیفیت هوا: `https://air-quality-api.open-meteo.com/v1/air-quality`
- جست‌وجوی شهر: `https://geocoding-api.open-meteo.com/v1/search`
- ژئوکدینگ معکوس: `https://nominatim.openstreetmap.org/reverse`

تنظیمات و شهرهای ذخیره‌شده با `SharedPreferences` روی دستگاه نگهداری می‌شوند.

## 🚀 اجرا و ساخت | Getting Started

نیازمندی: Flutter SDK، Android SDK و JDK 17.

```bash
cd app
flutter pub get
flutter run
```

ساخت APK انتشار:

```bash
flutter build apk --release --split-per-abi
```

خروجی‌ها در `app/build/app/outputs/flutter-apk/` ساخته می‌شوند. گردش‌کار GitHub Actions نیز با هر push روی `main` و با تگ‌های `v*` به‌صورت خودکار APKها را می‌سازد و برای تگ‌ها Release منتشر می‌کند.

## 🌐 نسخه وب قدیمی | Legacy Web Version

نسخه وب PHP/JavaScript قبلی هنوز در ریشه مخزن (`index.php` و `get_weather.php`) باقی مانده است. تمرکز نسخه فعلی روی اپلیکیشن Flutter اندروید است.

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
