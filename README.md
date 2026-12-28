<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/logo-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="docs/logo-light.png">
    <img alt="LinoVPN" src="docs/logo-light.png" width="240">
  </picture>

  <h1>LinoVPN برای اندروید، اندروید تی‌وی و ویندوز</h1>
  <p><b>کلاینت هوشمند، سبک و مقاوم در برابر محدودیت‌های اینترنتی — مجهز به هسته Xray-core v26.12.27، Aether 2.5.1 (WARP/MASQUE)، Psiphon و Tor</b></p>

  <p>
    <a href="README.md"><b>🇮🇷 فارسی (پیش‌فرض)</b></a> •
    <a href="README.en.md">🇬🇧 English</a>
  </p>

  <p>
    <a href="https://github.com/HamidOffline/linovpn/releases/latest">
      <img src="https://img.shields.io/github/v/release/HamidOffline/linovpn?label=%D8%A2%D8%AE%D8%B1%DB%8C%D9%86%20%D9%86%D8%B3%D8%AE%D9%87&color=D4A017&style=for-the-badge" alt="Latest Release">
    </a>
    <a href="https://t.me/LinoVPN">
      <img src="https://img.shields.io/badge/%DA%A9%D8%A7%D9%86%D8%A7%D9%84%20%D8%AA%D9%84%DA%AF%D8%B1%D8%A7%D9%85-%40LinoVPN-00B4E6?style=for-the-badge&logo=telegram&logoColor=white" alt="Telegram Channel">
    </a>
    <a href="https://t.me/LinoVPNSup">
      <img src="https://img.shields.io/badge/%D9%BE%D8%B4%D8%AA%DB%8C%D8%A8%D8%A7%D9%86%DB%8C-%40LinoVPNSup-00A878?style=for-the-badge&logo=telegram&logoColor=white" alt="Support">
    </a>
  </p>
</div>

---

<div dir="rtl">

## 📥 دانلود مستقیم آخرین نسخه (`v3.1.0`)

### 📱 نسخه اندروید و اندروید تی‌وی (Android / Android TV)

> **نکته مهم درباره به‌روزرسانی درون‌برنامه‌ای:** تمام نسخه‌های رسمی **LinoVPN** با کلید امضای اختصاصی و دائمی منتشر می‌شوند؛ کاربران نسخه‌های قبلی (`v3.0.4`، `v3.0.5` و `v3.0.6`) می‌توانند مستقیماً از داخل برنامه یا با نصب فایل جدید، **بدون حذف نسخه قبلی و بدون از دست رفتن اشتراک‌ها** به `v3.1.0` ارتقا دهند.

| نسخه / معماری پردازنده | توضیح و دستگاه‌های سازگار | لینک دانلود مستقیم |
| :--- | :--- | :---: |
| **ARM64 (`arm64-v8a` — معماری ۸)** | ✅ **پیشنهادی** برای تقریباً تمام گوشی‌ها و تلویزیون‌های جدید اندروید (۶۴ بیتی) — حجم سبک‌تر (~81 MB) | [⬇️ دانلود مستقیم (arm64-v8a)](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_arm64-v8a.apk) |
| **ARMv7 (`armeabi-v7a` — معماری ۷)** | مناسب گوشی‌ها، تبلت‌ها و اندرویدباکس‌های قدیمی‌تر (۳۲ بیتی) | [⬇️ دانلود مستقیم (armeabi-v7a)](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_armeabi-v7a.apk) |
| **Universal (یونیورسال)** | قابل نصب روی تمام معماری‌های ۳۲ و ۶۴ بیتی | [⬇️ دانلود مستقیم (Universal)](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_universal.apk) |

### 💻 نسخه ویندوز (Windows 10 / 11 — ۶۴ بیتی)

| نسخه ویندوز | توضیح | لینک دانلود مستقیم |
| :--- | :--- | :---: |
| **نسخه نصبی (`Setup.exe`)** | ✅ **پیشنهادی** — نصب کامل همراه با میانبر دسکتاپ، آیکون اختصاصی کنار ساعت و آپدیت درون‌برنامه‌ای | [⬇️ دانلود نسخه نصبی ویندوز](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_Windows_x64_Setup.exe) |
| **نسخه پورتابل (`Portable.zip`)** | بدون نیاز به نصب — فقط از حالت فشرده خارج و `LinoVPN.exe` را اجرا کنید | [⬇️ دانلود نسخه پورتابل ویندوز](https://github.com/HamidOffline/linovpn/releases/download/v3.1.0/LinoVPN_3.1.0_Windows_x64_Portable.zip) |

> 📦 مشاهده تمام نسخه‌ها و تغییرات در صفحه [Releases](https://github.com/HamidOffline/linovpn/releases).

---

## ✨ ویژگی‌های جدید و کلیدی LinoVPN `v3.1.0`

### 🎨 طراحی نوین طلایی (Gold)، تایپوگرافی وزیرمتن و رابط فشرده
- **تم جدید طلایی لوکس (Royal Gold) + آبی کلاسیک لینو:** سازگار با حالت روز و شب (🌙 / ☀️) در موبایل، اندروید تی‌وی و ویندوز.
- **فونت وزیرمتن (Vazirmatn) و منوهای کامل فارسی:** تایپوگرافی یکپارچه فارسی در تمام صفحات، دیالوگ‌ها و منوها به‌صورت پیش‌فرض.
- **کارت‌های فشرده و قاب‌دار کانفیگ‌ها:** طراحی اختصاصی و کم‌حجم برای نمایش تعداد بسیار بیشتری از سرورها در یک نگاه، سازگار با هر دو تم طلایی و آبی.
- **آیکون اختصاصی کنار ساعت ویندوز (System Tray) و دکمه سریع نوتیفیکیشن اندروید (Quick Settings Tile):** نمایش وضعیت اتصال با لوگوی اختصاصی LinoVPN.
- **به‌روزرسانی مستقیم درون‌برنامه‌ای:** دریافت پروکسی‌محور و نصب مستقیم نسخه‌های جدید از داخل برنامه روی موبایل، اندروید تی‌وی و ویندوز.

### ⚡ اتصال هوشمند و تجربه کاربری یکپارچه (موبایل، تی‌وی و ویندوز)
- **راه‌اندازی سریع در اولین اجرا (Onboarding):** دریافت لینک اشتراک یا کانفیگ، پینگ خودکار و اتصال به سریع‌ترین سرور.
- **نوار وضعیت کپسولی پیشرفته:** نمایش پینگ واقعی، **کشور و IP خروجی**، **سرعت لحظه‌ای دانلود و آپلود** و **حجم مصرفی کل نشست**.
- **کارت اطلاعات اشتراک در صفحه اصلی:** نمایش حجم مصرفی، تاریخ انقضا، نوار پیشرفت حجم، لینک پشتیبانی و دکمه‌های **رفرش اشتراک** و **پینگ یک‌جا**.
- **نسل جدید رابط کاربری Android TV (نسخه ۲.۴.۹):** ناوبری کامل با کنترل تلویزیون (D-pad) در تمام بخش‌ها، ویرایشگر کامل پروفایل‌ها، اشتراک‌ها، قوانین مسیریابی، تقسیم تونل برنامه‌ها و آپدیت درون‌برنامه‌ای.
- **نسل جدید ویندوز (بر پایه ۸.۰.۶ Desktop):** رابط مدرن با مرتب‌سازی Drag & Drop، گردش کار خودکار اشتراک‌ها، پیش‌تبدیل دامنه به IP، حذف خودکار کانفیگ‌های ناامن، WebUI/WebAPI، حالت **پروکسی سیستم** و **TUN (`wintun` با `Xray routeOnly` مستقل)**.

### 🚀 آخرین هسته‌های ضدفیلترینگ (`Xray v26.12.27` + `Aether 2.5.1`)
- پشتیبانی کامل از پروتکل‌ها و بسترهای روز:
  - `VLESS` (`Reality`، `XHTTP`، **`xDrive`**، `ML-KEM 768`، `Vision`، `HTTPUpgrade`، `WebSocket`، `gRPC`، `TCP`)
  - `MASQUE (+WARP)`، `VMess`، `Trojan`، `Shadowsocks`، `Hysteria2` (جهش پورت سراسری و مبهم‌سازی)، `WireGuard`، `SOCKS5`، `HTTP`
- پشتیبانی کامل از **تنظیمات Mux مجزا برای هر کانفیگ**، **SNI-Spoofing (zero copy)**، پریست‌های جدید `dialMode` (`oob.0,0`، `ttl.10`، `Decoy222.auto.chatgpt.com`)، **FinalMask**، **TLS Fragment**، **UDP Noise**، **ECH** و **CurvePreferences**.
- موتور کامل **Aether `v2.5.1`** با پیش‌فرض بهینه MASQUE SNI، امکان Handshake از طریق **Psiphon** (IPv4/IPv6)، شبکه **Tor / Lyrebird**، اسکنر نقطه اتصال و دریافت خودکار کلیدهای جدید WARP.
- قوانین مسیریابی و فایل‌های GeoIP / GeoSite بهینه ایران (`FDeghy`).

---

## 📞 ارتباط و پشتیبانی
- **کانال رسمی تلگرام:** [@LinoVPN](https://t.me/LinoVPN)
- **پشتیبانی آنلاین:** [@LinoVPNSup](https://t.me/LinoVPNSup)
- **گزارش مشکل و پیشنهادها:** [GitHub Issues](https://github.com/HamidOffline/linovpn/issues)

</div>
