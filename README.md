# arduino-mirror


```markdown
<div align="center">

# Arduino Mirror — Boards & Libraries for Unrestricted Access

**A self-hosted mirror of Arduino board packages and the most popular libraries, built for developers who keep hitting timeouts, blocked connections, or slow downloads from `downloads.arduino.cc`.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![GitHub Actions](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?logo=github-actions&logoColor=white)](../../actions)
[![Releases](https://img.shields.io/github/v/release/sedayazadi3-netizen/arduino-mirror?label=boards)](../../releases)
[![Libraries](https://img.shields.io/github/v/release/sedayazadi3-netizen/arduino-libraries-mirror?label=libraries)](https://github.com/sedayazadi3-netizen/arduino-libraries-mirror/releases)

</div>

---

## Overview

This repository mirrors **Arduino board packages** (AVR, SAM, SAMD, mbed, Renesas) and links to a companion repository that mirrors **~2,000 of the most popular Arduino libraries**. Everything is refreshed automatically through GitHub Actions, so you always get recent versions without depending on the official Arduino download servers.

### Quick facts

| Item | Value |
|------|-------|
| Board architectures mirrored | `avr`, `sam`, `samd`, `mbed`, `renesas` |
| Libraries mirrored | ~2,000 (ESP + AVR groups) |
| Update schedule | Weekly (boards: Mondays, libraries: Sundays) |
| Storage | GitHub Releases (verified SHA-256) |
| Setup | One-click script for Windows, shell script for Linux/macOS |

---

## Why this project exists

If you have ever seen **Arduino IDE stuck on "Downloading packages…"** or **Library Manager failing with timeout errors**, you already know the pain. The official servers are sometimes slow or unreachable depending on your network. This project solves that by:

1. Fetching the official `package_index.json` and `library_index.json`.
2. Selecting the latest stable versions of the requested packages.
3. Downloading each archive and verifying its checksum.
4. Uploading files to GitHub Releases.
5. Rewriting the index files so every `url` points to the mirrored release.
6. Committing the rewritten index to `main`, where the Arduino IDE can read it.

---

## Repository layout

```

arduino-mirror/
├── .github/
│   └── workflows/
│       └── mirror.yml          # weekly refresh of board packages
├── windows/
│   ├── setup-arduino.bat       # double-click launcher
│   └── setup-arduino.ps1       # PowerShell logic
├── linux/
│   └── setup-arduino.sh        # Bash + Python helper
├── build_mirror.py             # board-package mirror builder
├── package_index.json          # generated index (committed to main)
└── README.md

```

Companion repository:
[`arduino-libraries-mirror`](https://github.com/sedayazadi3-netizen/arduino-libraries-mirror)

---

## Installation

### Windows

1. Close Arduino IDE completely.
2. Open the `windows/` folder.
3. Double-click `setup-arduino.bat`.
   - If Windows SmartScreen appears, choose **More info → Run anyway**.
4. Reopen Arduino IDE.

The script:

- backs up your existing `arduino-cli.yaml` as `arduino-cli.yaml.bak-YYYYMMDD-HHMMSS`;
- merges the mirror board URL and the third-party URLs (ESP32, ESP8266, STM32, RP2040) into `board_manager.additional_urls`;
- sets `library.index_url` to the companion libraries mirror;
- writes back UTF-8 without BOM.

### Linux / macOS

1. Close Arduino IDE completely.
2. Open a terminal in the `linux/` folder.
3. Make the script executable once:
   ```bash
   chmod +x setup-arduino.sh
```

4. Run it:
   ```bash
   ./setup-arduino.sh
   ```

The script behaves exactly like the Windows version and requires python3.

---

Configuration applied

Board Manager URLs

The following URLs are merged into board_manager.additional_urls:

· https://raw.githubusercontent.com/sedayazadi3-netizen/arduino-mirror/main/package_index.json (mirror)
· ESP32 (package_esp32_index.json)
· ESP8266 (package_esp8266com_index.json)
· STM32 (package_stmicroelectronics_index.json)
· RP2040 (package_rp2040_index.json)

Library index

library.index_url is set to:

```
https://raw.githubusercontent.com/sedayazadi3-netizen/arduino-libraries-mirror/main/library_index.json
```

---

How to use after setup

1. Open Arduino IDE.
2. Go to Tools → Board → Boards Manager and install your board.
3. Go to Sketch → Include Library → Manage Libraries and install any library.
4. Boards and libraries are fetched from this mirror whenever possible.

---

Update schedule

Workflow Source Cron
Boards downloads.arduino.cc/packages/package_index.json 0 3 * * 1 (Mondays 03:00 UTC)
Libraries downloads.arduino.cc/libraries/library_index.json 0 4 * * 0 (Sundays 04:00 UTC)

You can also trigger any workflow manually from Actions → mirror → Run workflow.

Because the indices are refreshed weekly, brand-new library or core releases may take a few days to appear. Checksums are always verified before upload; failed items are reported in meta/stats.json.

---

Manual setup (if you prefer not to run scripts)

1. Locate your arduino-cli.yaml:
   · Windows: %LOCALAPPDATA%\Arduino15\arduino-cli.yaml
   · macOS: ~/Library/Arduino15/arduino-cli.yaml
   · Linux: ~/.arduino15/arduino-cli.yaml
2. Add or update:
   ```yaml
   board_manager:
     additional_urls:
       - https://raw.githubusercontent.com/sedayazadi3-netizen/arduino-mirror/main/package_index.json
       - https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json
       - https://raw.githubusercontent.com/esp8266/esp8266.github.io/master/stable/package_esp8266com_index.json
   library:
     index_url: https://raw.githubusercontent.com/sedayazadi3-netizen/arduino-libraries-mirror/main/library_index.json
   ```
3. Restart Arduino IDE.

---

Troubleshooting

Symptom Fix
download failed: 404 The mirrored file has not been uploaded yet. Wait for the next weekly run or trigger the workflow manually.
checksum mismatch The upstream file changed after the index was fetched. Re-run the workflow.
Arduino IDE ignores the new URL Ensure the IDE was fully closed before running the script, then restart it.
API rate limit exceeded in Actions Reduce MAX_LIBRARIES or increase the sleep delay between upload batches.
file_count limited to 1000 assets The 1,000-asset-per-release limit was hit. Libraries are split across two releases (libraries-mirror-esp, libraries-mirror-avr); boards fit easily in one.

---

Credits & license

· Powered by the official Arduino CLI and Arduino IDE ecosystems.
· Distributed under the MIT License. See LICENSE for details.

---

A closing note

We try to make our development as enduring as the poems of Hafez.

---

---

<div align="right">

آینه آردوینو — بردها و کتابخانه‌ها برای دسترسی بدون محدودیت

آینه‌ای خودکار از بسته‌های برد آردوینو و محبوب‌ترین کتابخانه‌ها، ساخته‌شده برای توسعه‌دهندگانی که مدام با قطعی، کندی یا خطای دانلود از downloads.arduino.cc روبه‌رو می‌شوند.

</div>

---

نمای کلی

این مخزن بسته‌های برد آردوینو (AVR، SAM، SAMD، mbed، Renesas) را آینه می‌کند و به مخزن همراهی لینک می‌دهد که حدود ۲٬۰۰۰ کتابخانه پرکاربرد آردوینو را پوشش می‌دهد. همه‌چیز به‌صورت خودکار از طریق GitHub Actions به‌روز می‌شود تا همیشه نسخه‌های تازه را داشته باشید، بدون وابستگی به سرورهای رسمی آردوینو.

چند نکته سریع

مورد مقدار
معماری‌های برد آینه‌شده avr، sam، samd، mbed، renesas
کتابخانه‌های آینه‌شده حدود ۲٬۰۰۰ (گروه‌های ESP و AVR)
زمان‌بندی به‌روزرسانی هفتگی (بردها: دوشنبه‌ها، کتابخانه‌ها: یکشنبه‌ها)
محل ذخیره GitHub Releases (با تأیید SHA-256)
راه‌اندازی اسکریپت تک‌کلیکی ویندوز، اسکریپت شل لینوکس/مک

---

چرا این پروژه ساخته شد

اگر تا حالا با گیر کردن Arduino IDE روی «Downloading packages…» یا خطای timeout در Library Manager روبه‌رو شده باشید، دردش را می‌شناسید. سرورهای رسمی آردوینو گاهی کند یا از برخی شبکه‌ها غیرقابل دسترس هستند. این پروژه این مشکل را این‌طور حل می‌کند:

1. دریافت package_index.json و library_index.json رسمی.
2. انتخاب آخرین نسخه پایدار بسته‌های موردنیاز.
3. دانلود هر آرشیو و بررسی checksum آن.
4. آپلود فایل‌ها در GitHub Releases.
5. بازنویسی فایل‌های index به‌طوری‌که هر url به Release آینه اشاره کند.
6. کامیت کردن index بازنویسی‌شده در شاخه main تا Arduino IDE بتواند آن را بخواند.

---

ساختار مخزن

```
arduino-mirror/
├── .github/
│   └── workflows/
│       └── mirror.yml          # به‌روزرسانی هفتگی بسته‌های برد
├── windows/
│   ├── setup-arduino.bat       # لانچر با دابل‌کلیک
│   └── setup-arduino.ps1       # منطق PowerShell
├── linux/
│   └── setup-arduino.sh        # Bash + کمک‌کننده پایتون
├── build_mirror.py             # سازنده آینه بسته‌های برد
├── package_index.json          # index تولیدشده (کامیت‌شده در main)
└── README.md
```

مخزن همراه:
arduino-libraries-mirror

---

نصب

ویندوز

1. Arduino IDE را کامل ببندید.
2. پوشه windows/ را باز کنید.
3. روی setup-arduino.bat دابل‌کلیک کنید.
   · اگر SmartScreen ویندوز ظاهر شد، More info → Run anyway را انتخاب کنید.
4. Arduino IDE را دوباره باز کنید.

اسکریپت این کارها را انجام می‌دهد:

· از arduino-cli.yaml فعلی با نام arduino-cli.yaml.bak-YYYYMMDD-HHMMSS بکاپ می‌گیرد؛
· URL برد آینه و URLهای شخص ثالث (ESP32، ESP8266، STM32، RP2040) را در board_manager.additional_urls ادغام می‌کند؛
· library.index_url را روی مخزن کتابخانه‌ها تنظیم می‌کند؛
· فایل را با UTF-8 بدون BOM می‌نویسد.

لینوکس / مک

1. Arduino IDE را کامل ببندید.
2. ترمینال را در پوشه linux/ باز کنید.
3. یک‌بار مجوز اجرا بدهید:
   ```bash
   chmod +x setup-arduino.sh
   ```
4. اجرا کنید:
   ```bash
   ./setup-arduino.sh
   ```

اسکریپت دقیقاً مثل نسخه ویندوز عمل می‌کند و به python3 نیاز دارد.

---

تنظیماتی که اعمال می‌شود

URLهای Boards Manager

URLهای زیر در board_manager.additional_urls ادغام می‌شوند:

· https://raw.githubusercontent.com/sedayazadi3-netizen/arduino-mirror/main/package_index.json (آینه)
· ESP32 (package_esp32_index.json)
· ESP8266 (package_esp8266com_index.json)
· STM32 (package_stmicroelectronics_index.json)
· RP2040 (package_rp2040_index.json)

ایندکس کتابخانه‌ها

library.index_url روی این آدرس تنظیم می‌شود:

```
https://raw.githubusercontent.com/sedayazadi3-netizen/arduino-libraries-mirror/main/library_index.json
```

---

بعد از راه‌اندازی چطور استفاده کنیم؟

1. Arduino IDE را باز کنید.
2. به Tools → Board → Boards Manager بروید و برد خود را نصب کنید.
3. به Sketch → Include Library → Manage Libraries بروید و کتابخانه دلخواه را نصب کنید.
4. بردها و کتابخانه‌ها هرجا ممکن باشد از این آینه دریافت می‌شوند.

---

زمان‌بندی به‌روزرسانی

Workflow منبع Cron
بردها downloads.arduino.cc/packages/package_index.json 0 3 * * 1 (دوشنبه‌ها ۰۳:۰۰ UTC)
کتابخانه‌ها downloads.arduino.cc/libraries/library_index.json 0 4 * * 0 (یکشنبه‌ها ۰۴:۰۰ UTC)

هر workflow را می‌توانید دستی هم اجرا کنید: Actions → mirror → Run workflow.

چون indexها هفتگی به‌روز می‌شوند، ممکن است نسخه‌های تازه چند روز دیرتر ظاهر شوند. checksum همیشه قبل از آپلود بررسی می‌شود و موارد ناموفق در meta/stats.json گزارش می‌شوند.

---

راه‌اندازی دستی (اگر نمی‌خواهید اسکریپت اجرا کنید)

1. مسیر arduino-cli.yaml را پیدا کنید:
   · ویندوز: %LOCALAPPDATA%\Arduino15\arduino-cli.yaml
   · مک: ~/Library/Arduino15/arduino-cli.yaml
   · لینوکس: ~/.arduino15/arduino-cli.yaml
2. این را اضافه یا به‌روز کنید:
   ```yaml
   board_manager:
     additional_urls:
       - https://raw.githubusercontent.com/sedayazadi3-netizen/arduino-mirror/main/package_index.json
       - https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json
       - https://raw.githubusercontent.com/esp8266/esp8266.github.io/master/stable/package_esp8266com_index.json
   library:
     index_url: https://raw.githubusercontent.com/sedayazadi3-netizen/arduino-libraries-mirror/main/library_index.json
   ```
3. Arduino IDE را ری‌استارت کنید.

---

رفع اشکال

نشانه راه‌حل
download failed: 404 فایل آینه هنوز آپلود نشده. منتظر اجرای هفتگی بعدی بمانید یا workflow را دستی اجرا کنید.
checksum mismatch فایل بالادستی بعد از دریافت index تغییر کرده. workflow را دوباره اجرا کنید.
Arduino IDE URL جدید را نادیده می‌گیرد مطمئن شوید IDE قبل از اجرای اسکریپت کامل بسته بوده، سپس دوباره بازش کنید.
API rate limit exceeded در Actions MAX_LIBRARIES را کم کنید یا sleep بین دسته‌های آپلود را بیشتر کنید.
file_count limited to 1000 assets سقف ۱۰۰۰ فایل در هر Release پر شده. کتابخانه‌ها بین دو Release (libraries-mirror-esp و libraries-mirror-avr) تقسیم می‌شوند؛ بردها راحت در یک Release جا می‌شوند.

---

اعتبارها و مجوز

· ساخته‌شده بر پایه اکوسیستم رسمی Arduino CLI و Arduino IDE.
· منتشرشده تحت مجوز MIT. جزئیات در LICENSE.

---

حرف آخر

تلاش می‌کنیم تا توسعه ما همانند اشعار حافظ ماندگار شود.

```

---

###
