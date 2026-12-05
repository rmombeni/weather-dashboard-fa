# امضای نسخه انتشار اندروید | Android Release Signing

نسخه‌ای که در بازار، مایکت یا گیت‌هاب منتشر می‌شود باید با یک **کلید ثابت** امضا شود. اگر کلید عوض شود، کاربران نمی‌توانند نسخه جدید را روی نسخه قبلی نصب کنند و فروشگاه به‌روزرسانی را رد می‌کند.

## اطلاعات کلید فعلی

| مورد | مقدار |
|---|---|
| فایل کی‌استور | `weather-timit-ir.jks` (خارج از مخزن) |
| Alias | `weather_timit_ir` |
| الگوریتم | RSA 4096 / PKCS12 |
| SHA-256 | `77:3C:9B:F2:7C:6D:F9:41:A4:96:F4:8F:68:2B:E4:DC:1D:E9:86:4A:26:98:98:F8:2A:3B:E2:F3:F1:21:C0:E3` |

> این کلید را در جای امن (حداقل دو نسخه پشتیبان، مثلاً یک نسخه آفلاین و یک نسخه در مدیر رمز) نگه دارید. گم شدن آن یعنی انتشار نسخه جدید در همان بسته غیرممکن می‌شود.

## ۱. ساخت کلید (فقط اگر کلید ندارید)

```bash
keytool -genkeypair -v \
  -keystore weather-timit-ir.jks \
  -alias weather_timit_ir \
  -keyalg RSA -keysize 4096 -validity 10000 \
  -dname "CN=HavaShenasi, OU=Mobile, O=Timit, L=Tehran, C=IR"
```

رمز کی‌استور و رمز کلید را در جای امن ذخیره کنید. بهتر است هر دو یکی باشند تا تنظیمات ساده‌تر شود.

## ۲. تنظیم محلی

پس از scaffold کردن پروژه اندروید (طبق README):

```bash
cp /path/to/release.jks app/android/release.jks
cat > app/android/key.properties <<'EOF'
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=release
storeFile=../release.jks
EOF
```

`app/android/` و `key.properties` در `.gitignore` هستند و نباید commit شوند.

سپس:

```bash
cd app
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
```

## ۳. تنظیم GitHub Actions

چهار Secret در مخزن تنظیم کنید (Settings → Secrets and variables → Actions):

| Secret | مقدار |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | خروجی `base64 -w0 release.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | رمز کی‌استور |
| `ANDROID_KEY_ALIAS` | `release` |
| `ANDROID_KEY_PASSWORD` | رمز کلید (اگر یکی است، همان رمز کی‌استور) |

با GitHub CLI:

```bash
base64 -w0 release.jks | gh secret set ANDROID_KEYSTORE_BASE64 -R rmombeni/weather-dashboard-fa
gh secret set ANDROID_KEYSTORE_PASSWORD -R rmombeni/weather-dashboard-fa
gh secret set ANDROID_KEY_ALIAS -R rmombeni/weather-dashboard-fa --body release
gh secret set ANDROID_KEY_PASSWORD -R rmombeni/weather-dashboard-fa
```

> در Termux ممکن است `base64 -w0` پشتیبانی نشود؛ از `base64 release.jks | tr -d '\n'` استفاده کنید.

## ۴. بررسی امضا

```bash
# مسیر build-tools را پیدا کنید
ls "$ANDROID_SDK_ROOT/build-tools"

"$ANDROID_SDK_ROOT/build-tools/35.0.0/apksigner" verify --print-certs \
  app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

باید `CN=HavaShenasi` و SHA-256 بالا را ببینید. برای بررسی گواهی:

```bash
keytool -printcert -jarfile app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

## ۵. قواعد مهم فروشگاه

- **همان بسته** (`weather.timit.ir`) و **همان کلید** برای همه به‌روزرسانی‌ها.
- `versionCode` باید در هر انتشار بزرگ‌تر شود (در `app/pubspec.yaml` بعد از `+`).
- حداقل `targetSdk` برای مایکت ۳۴ و برای بازار ۳۲ است؛ این پروژه روی ۳۵ تنظیم شده.
- پشتیبانی از ۶۴ بیت الزامی است؛ APK `arm64-v8a` را همیشه منتشر کنید.
- فایل‌های `*.jks`، `*.keystore` و `key.properties` را هرگز در Git قرار ندهید.
- قبل از آپلود، APK را با `apksigner verify` بررسی کنید.
