# Silicon Forge · 0.3.0

[دانلود بازی ویندوز ۶۴ بیتی](https://github.com/Daronely/Silicon-Forge/releases/latest/download/SiliconForge.exe) · [Release notes](https://github.com/Daronely/Silicon-Forge/releases/latest) · [Simulation](docs/simulation.md)

## از اتاق خالی تا مرکز داده

«بازی جدید» را در یک جایگاه خالی شروع کن. ذخیره‌های نسخه‌های قبلی تجهیزات و محیط گرافیکی را حفظ می‌کنند. برای تجربهٔ سیم‌کشی و سیستم اولیه، جایگاه جدید بساز.

![اتاق شروع](docs/empty.png)

۱. با ۷۵۰ دلار وارد بخش «تجهیزات» شو. میز، کیس شش‌قطعه‌ای و مانیتور را سفارش بده. می‌توانی هم‌زمان مودم هم بخری.

۲. وقتی میز رسید، محل نصب را انتخاب کن و «نصب» را بزن. پس از آماده شدن میز، کیس و مانیتور را نصب کن. ساخت هر وسیله زمان جداگانه دارد.

۳. روشن کردن را بزن. از چپ به راست کابل‌های برق و تصویر را با کد یکسان وصل کن. می‌توانی کابل را بکشی یا روی دو سر آن کلیک کنی. برای اینترنت کابل WAN و برای رک کابل LAN لازم است.

![سیم‌کشی](docs/wiring.png)

۴. در ترمینال از دکمه‌های فارسی استفاده کن یا دستور بنویس. برای اولین فروش به ترتیب دستورهای زیر را اجرا کن. بعد از آموزش صبر کن تا وضعیت READY شود.

```text
jobs
accept 1
train
sell
```

![ترمینال شبیه‌سازی‌شده](docs/terminal.png)

۵. با مودم متصل، دستور `db` یک درخواست پایگاه داده نشان می‌دهد. ستون بعد از WHERE را پیدا کن و برای همان ستون ایندکس بساز. مثلاً اگر ستون region بود، `index region` را بزن.

۶. برای محیط گرافیکی، از «تجهیزات» وارد «گسترش خانه» شو و سیستم پیشرفته را بخر و نصب کن. برای میزبانی، خانه را گسترش بده، مودم و رک نصب کن، کابل شبکه را وصل کن و از مرکز داده سرور بخر. هر سرور به انتخاب تو درآمد اجاره یا سرعت آموزش می‌دهد.

![اتاق گسترش‌یافته](docs/lab.png)

## طراحی پردازنده

در «ساخت» تعداد هسته، فرکانس، فناوری و سوکت را مشخص کن. هزینهٔ طراحی ۲۰ دلار است و هزینهٔ تولید جدا حساب می‌شود. طرح هشت هسته‌ای با فرکانس ۳٫۲ گیگاهرتز، فناوری ۷ نانومتری و سوکت A روی سیستم اولیه جواب می‌دهد. برای نصب از «نمایش در کیس» استفاده کن.

![طراحی تراشه](docs/chip.png)

## Play in English

Run the unsigned portable Windows x64 executable with OpenGL 3.3 support. Select English in the menu. Start in an empty slot with $750. Order a desk, PC kit and monitor from Supply. Choose the desk position before installation. Install the remaining deliveries when the desk is ready. Press Power on, patch both AC leads and HDMI by matching port codes, then boot again.

Use the buttons or type the commands above. The game implements a simulated shell with a fixed command list. It cannot execute system commands. Try `status`, `tune`, `speed`, `discard`, `cancel`, `shop` and `upgrade`. For manual settings use `tune 3 2 1 6` for 30k examples, curated quality, a small model and six epochs.

Install Wi-Fi and connect WAN for database work. Use `db`, then match the query column with `index region`, `index client` or `index sku`. Use Supply → Expansion to buy and install a Pro PC for the graphical desktop. Add rooms, racks and a LAN cable for server hosting.

| Control | Action |
| --- | --- |
| Left click | Select equipment, parts and ports |
| Right drag or Q / E | Orbit |
| Wheel / middle drag / R | Zoom / pan / reset |
| 1 through 4 | Jobs, Train, Shop, Data center on desktop |
| Esc / F11 | Back or pause / toggle fullscreen |

Save updates the current slot. Menu → Save as copies the game to a different slot. Autosaves are in `%APPDATA%\Godot\app_userdata\Silicon Forge` under lab.json, lab2.json and lab3.json. Back up saves before updating. Loading a v0.1 or v0.2 save upgrades it to schema 3 and keeps desktop access. Delivery and construction account for time away on load. Training and rental income only advance during play.

## Development

Open project.godot in Godot 4.7.2 stable and press F5. Install matching official Windows templates before export.

```sh
godot --headless --import
godot --headless -s tests/run.gd
godot --headless -s tests/layout.gd
mkdir -p build
godot --headless --export-release Windows build/SiliconForge.exe
```

The economy, network and AI workloads are local simulations. No backend or real machine learning is required. The Windows build was smoke-tested under Wine on Linux.

[Godot](docs/GODOT-LICENSE.txt) · [Engine notices](https://godotengine.org/license/) · [Vazirmatn](docs/Vazirmatn-OFL.txt) · [IBM Plex Mono](docs/PlexMono-OFL.txt)
