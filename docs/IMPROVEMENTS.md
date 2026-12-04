# بهبودهای هواشناسی — وضعیت اجرا

این فایل یادداشت کاری من است تا بدانم از فهرست بهبودها کدام بخش تکمیل شده، کدام
نیمه‌کاره مانده و کدام به محیط/انتشار بیرونی وابسته است.

آخرین به‌روزرسانی: ۲۰۲۶-۱۲-۰۴

> محدودیت محیط: Flutter SDK به‌صورت محلی نصب نیست. صحت سینتکس Dart با
> `dart format` بررسی شده و CI با Flutter stable، `flutter analyze`،
> `flutter test`، کامپایل کد نیتیو و ساخت APK را اجرا می‌کند. رفتار ویجت،
> اعلان و بررسی پس‌زمینه روی دستگاه واقعی هنوز تأیید نشده است.

## خلاصه وضعیت

| بخش | وضعیت | یادداشت |
|---|---|---|
| اشتراک/کپی خلاصه هوا و نمایش روی نقشه | تکمیل‌شده | منوی اشتراک در شیت جزئیات + `weather_summary.dart` |
| مرتب‌سازی شهرها و شهر پیش‌فرض | تکمیل‌شده | کشیدن‌ورهاکردن + ذخیره ترتیب و ستاره پیش‌فرض |
| تاریخچه جست‌وجو | تکمیل‌شده | چیپ‌های اخیر در صفحه شهرها + ذخیره در SharedPreferences |
| تشخیص زبان سیستم در اولین اجرا | تکمیل‌شده | بدون بازنویسی انتخاب قبلی کاربر |
| کارت هشدارهای محلی | تکمیل‌شده | آستانه‌های بارش/باد/گرما/سرما/برف/AQI/UV |
| نمودار ساعتی کیفیت هوا | تکمیل‌شده | از `AirQuality.hours` + `_AqiHourStrip` |
| اوقات گرگ‌ومیش | تکمیل‌شده | محاسبه خورشیدی محلی در `utils/sun.dart` |
| fallback خودکار منبع و هرس کش | تکمیل‌شده | Open-Meteo ↔ wttr.in + سقف ۸۰ ورودی LRU |
| nowcast بارش ۱۵ دقیقه‌ای | تکمیل‌شده | `minutely_15` + کارت دو ساعت آینده |
| sitemap/robots/hreflang و دانلود هوشمند | تکمیل‌شده | canonical، `?lang=`، sitemap و لینک `releases/latest` |
| ویجت صفحه اصلی اندروید | تکمیل‌شده | `AppWidgetProvider` نیتیو + layout + `MethodChannel`؛ کامپایل CI موفق |
| نوتیفیکیشن و رفرش پس‌زمینه | تکمیل‌شده | `AlarmManager` + `BroadcastReceiver` بدون WorkManager؛ کامپایل CI موفق |
| مقایسه تاریخی/میانگین اقلیمی | تکمیل‌شده | Open-Meteo Archive + `ClimateComparisonCard` |
| زوم/اسکرول نمودار ۷ روزه | تکمیل‌شده | `InteractiveViewer` با زوم دو انگشتی و pan |
| Material You و زمان‌بندی تم | تکمیل‌شده | `dynamic_color` + منطق طلوع/غروب |
| تست خودکار | تکمیل‌شده | تست مدل‌ها و قالب‌بندی + مرحله `flutter test` در CI |
| تست روی دستگاه واقعی | باقی‌مانده/مسدود | ویجت، اعلان و بررسی پس‌زمینه به دستگاه اندروید نیاز دارد |
| انتشار در Play/مایکت/بازار | باقی‌مانده | فرایند دستی/حساب فروشگاه |

## جزئیات

### تکمیل‌شده

- **اشتراک/کپی/نقشه:** `_WeatherActions` در `widgets/sheets.dart` با
  `buildWeatherSummary`, `shareWeatherSummary`, `copyWeatherSummary` و
  `openMap`. کلیدهای ترجمه بلااستفاده ранее (share/copy/map) اکنون استفاده
  می‌شوند.
- **شهرها:** `ReorderableListView` برای شهرهای ذخیره‌شده، ستاره شهر پیش‌فرض،
  `setDefaultCity`/`reorderSaved` در کنترلر، و چیپ‌های جست‌وجوهای اخیر با
  پاک‌کردن (`clearRecentSearches`).
- **زبان و ذخیره‌سازی:** `hasExplicitLanguage()` برای تشخیص اولین اجرا؛
  `defaultCityId` و `searchHistory` در `storage_service.dart`.
- **هشدارها:** `widgets/weather_alerts.dart` با حداکثر ۴ هشدار محلی از داده
  فعلی (بدون سرویس هشدار خارجی).
- **AQI ساعتی:** `_AqiHourStrip` در `forecast_widgets.dart`؛ `now` از
  `bundle.current.time` پاس داده می‌شود.
- **گرگ‌ومیش:** `utils/sun.dart` با الگوریتم NOAA؛ سه ردیف مدنی/دریایی/نجومی
  به `SunMoonCard` اضافه شد و در صفحه اصلی، پیش‌بینی و شیت‌ها `location` و
  `utcOffsetSeconds` پاس می‌شوند.
- **Nowcast:** مدل `MinutelyWeather`، پارس `minutely_15`، گتر `next2Hours`،
  و `widgets/nowcast.dart` در صفحه اصلی. برای حالت بدون بارش، شروع یا پایان
  بارش خلاصه متنی نشان داده می‌شود.
- **تاب‌آوری شبکه:** `_fetchWithFallback` بین Open-Meteo و wttr.in جابه‌جا
  می‌شود؛ اگر مدل انتخابی `minutely_15` را نپذیرد (HTTP 400)، درخواست بدون
  nowcast تکرار می‌شود تا پیش‌بینی اصلی از دست نرود. `_put` کش را با سقف ۸۰
  ورودی هرس می‌کند.
- **وب:** canonical، `hreflang` برای fa/en/x-default، `og:locale`/`og:url`/
  Twitter card، پارامتر `?lang=`، `docs/sitemap.xml`، `docs/robots.txt`، و
  تغییر لینک‌های APK/یادداشت انتشار به `releases/latest`.
- **ویجت صفحه اصلی:** `HavaWidgetProvider.kt`، `res/layout/hava_widget.xml`،
  `res/xml/hava_widget_info.xml` و ثبت receiver در مانیفست. `NativeBridge.sync`
  خلاصه دما/وضعیت/امروز را با `MethodChannel` به `SharedPreferences` مشترک
  می‌فرستد و ویجت با هر رفرش داده به‌روز می‌شود.
- **اعلان و پس‌زمینه:** `AlertScheduler.kt` با `AlarmManager` بررسی اولیه پس از
  ۱۰ دقیقه و تکرار هر ۳ ساعت؛ `WeatherAlertReceiver.kt` پیش‌بینی را از
  Open-Meteo می‌گیرد، آستانه‌های بارش/باد/گرما/یخبندان/برف/UV را بررسی می‌کند
  و برای جلوگیری از تکرار، امضای آخرین هشدار را ۱۲ ساعت نگه می‌دارد.
  `BootReceiver.kt` زمان‌بندی را پس از راه‌اندازی مجدد برمی‌گرداند.
  `POST_NOTIFICATIONS` فقط هنگام فعال‌کردن اعلان درخواست می‌شود.
- **مقایسه تاریخی:** مدل `ClimateComparison`، `WeatherApi.fetchClimate` و
  درخواست `archive-api.open-meteo.com` برای ۵ سال گذشته. کارت مقایسه میانگین
  ۷ روز آینده را با میانگین تاریخی نشان می‌دهد و در صفحه اصلی قرار گرفته است.
- **نمودار ۷ روزه:** `WeeklyTrendChart` با `InteractiveViewer`، زوم دو انگشتی،
  جابه‌جایی افقی و نمودار دما/بارش؛ در صفحه پیش‌بینی ادغام شده است.
- **Material You و تم زمانی:** وابستگی `dynamic_color`، پالت `AppPalette.tinted`،
  `AppTheme.lightFor(Color? seed)`/`darkFor`، `DynamicColorBuilder` و
  `effectiveThemeMode` با تایمر طلوع/غروب. تنظیمات `materialYou` و `followSun`
  ذخیره می‌شوند.
- **تست و CI:** `test/models_test.dart` و `test/format_test.dart` اضافه شدند و
  workflow مرحله `flutter test` را قبل از build اجرا می‌کند. نسخه به
  `2.4.0+8` و User-Agent به `HavaShenasi/2.4` به‌روز شد.

### باقی‌مانده و دلیل

- **تست روی دستگاه:** ویجت، درخواست مجوز اعلان، زمان‌بندی AlarmManager،
  بازیابی پس از reboot و نمایش اعلان فقط در CI کامپایل شده‌اند. محیط محلی
  دستگاه اندروید/Flutter ندارد و رفتار runtime باید دستی بررسی شود.
- **انتشار فروشگاه:** ساخت AAB/APK امضاشده و آپلود به Play/مایکت/بازار خارج از
  این مخزن و نیازمند حساب و مدارک فروشگاه است.

## نکته‌های فنی برای بعد

- کش اسنپ‌شات کامل در `SharedPreferences` مناسب نیست؛ در فرصت بعد به
  SQLite/فایل منتقل شود.
- حدود ۱۳۱ کلید ترجمه بلااستفاده وجود دارد؛ پس از تکمیل قابلیت‌ها پاک‌سازی شوند.
- `AirQualityCard` حالا `now` می‌گیرد؛ اگر جای دیگری استفاده شد، پاس‌دادن آن
  برای شروع نوار از ساعت جاری لازم است.
- کد نیتیو ویجت/اعلان از `SharedPreferences` مشترک با نام `hava_bridge` استفاده
  می‌کند؛ کلیدهای مهم: `latitude`، `longitude`، `notifications`، `temp`،
  `condition`، `meta`، `city`، `lastAlertSignature`.
- برای سازگاری `dynamic_color` با Flutter 3.50/material_ui، تم‌ها به‌جای
  `ColorScheme` فقط seed رنگ (`lightDynamic?.primary`) می‌گیرند.
- بررسی پس‌زمینه از exact alarm استفاده نمی‌کند و `setAndAllowWhileIdle` است؛
  بنابراین زمان اجرا ممکن است بسته به وضعیت دستگاه کمی جابه‌جا شود.
