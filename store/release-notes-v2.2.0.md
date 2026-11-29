## هواشناسب ۲.۲.۰ — طراحی تازه، آماده انتشار

نسخه‌ای که برای انتشار در کافه‌بازار و مایکت آماده شده است: هویت بصری جدید، صفحه شروع، صفحه درباره و حریم خصوصی، بهبود دسترسی و امضای انتشار ثابت.

### دانلود

| معماری | مناسب برای | فایل |
|---|---|---|
| `arm64-v8a` | اکثر گوشی‌های اندرویدی | [دانلود APK](https://github.com/rmombeni/weather-dashboard-fa/releases/download/v2.2.0/app-arm64-v8a-release.apk) |
| `armeabi-v7a` | گوشی‌های ۳۲ بیتی قدیمی‌تر | [دانلود APK](https://github.com/rmombeni/weather-dashboard-fa/releases/download/v2.2.0/app-armeabi-v7a-release.apk) |
| `x86_64` | شبیه‌سازها | [دانلود APK](https://github.com/rmombeni/weather-dashboard-fa/releases/download/v2.2.0/app-x86_64-release.apk) |

[مجموع کنترلی SHA-256](https://github.com/rmombeni/weather-dashboard-fa/releases/download/v2.2.0/SHA256SUMS.txt)

### تغییرات

- هویت بصری تازه با لوگوی اختصاصی هواشناسب
- صفحه شروع (Splash) هماهنگ با تم برنامه
- صفحه «درباره» با منابع داده، نسخه و لینک‌های پشتیبانی
- صفحه حریم خصوصی دوزبانه
- بهبود درخواست مجوز موقعیت مکانی با توضیح فارسی و مسیر تنظیمات
- پشتیبانی از تبلت و صفحه‌های عریض
- به‌روزرسانی خودکار هنگام بازگشت به برنامه
- پشتیبانی از کاهش انیمیشن و دسترسی‌پذیری بهتر
- رفع اشکال جای‌گیری ناوبری پایین
- ارتقای targetSdk به ۳۵ و امضای انتشار ثابت
- رفع اشکالات جزئی رابط و پایداری

### مشخصات فنی

- بسته: `ir.timit.weather_dashboard_fa`
- نسخه: `2.2.0` (versionCode `2004`)
- حداقل اندروید: ۷.۰ (API 24)
- هدف: API 35
- مجوزها: اینترنت + موقعیت تقریبی (اختیاری)
- بدون تبلیغات، بدون حساب کاربری، بدون ردیابی

### ⚠️ نکته مهم درباره امضا

نسخه ۲.۱.۰ با **کلید دیباگ** امضا شده بود. اگر آن نسخه را روی گوشی دارید، برای نصب ۲.۲.۰ ابتدا نسخه قبلی را حذف کنید. از این نسخه به بعد همه انتشارها با کلید انتشار ثابت امضا می‌شوند و به‌روزرسانی‌های آینده بدون حذف برنامه نصب خواهند شد.

### حریم خصوصی و پشتیبانی

- [سیاست حریم خصوصی](https://rmombeni.github.io/weather-dashboard-fa/privacy.html)
- [صفحه معرفی](https://rmombeni.github.io/weather-dashboard-fa/)
- پشتیبانی: [info@timit.ir](mailto:info@timit.ir)

---

### HavaShenasab 2.2.0

A store-ready release with a refreshed brand, native splash screen, About and Privacy pages, accessibility improvements, a fixed bottom navigation layout, and stable release signing.

**Note:** v2.1.0 was debug-signed. Uninstall it before installing v2.2.0. All future releases use the stable release key.
