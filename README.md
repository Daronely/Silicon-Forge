# Silicon Forge

**از یک اتاق خالی تا مرکز داده** · A bilingual 3D computer-building and data center sim

[دانلود مستقیم برای ویندوز ۶۴ بیتی](https://github.com/Daronely/Silicon-Forge/releases/download/v0.4.0/SiliconForge.exe) · [یادداشت انتشار و SHA-256](https://github.com/Daronely/Silicon-Forge/releases/tag/v0.4.0) · [English](#play-in-english) · [داستان](STORY.md) · [راهنمای توسعه با هوش مصنوعی](PROMPT.md)

![منوی فارسی سیلیکون فورج](docs/menu.png)

نیکا برای گلخانه‌اش یک سؤال دارد. هفتهٔ بعد چند گلدان ارکیده لازم دارد؟ تو ۷۵۰ دلار پول داری و حتی یک میز هم نداری. اولین رایانه‌ات را سر هم کن، با داده‌های فروش یک مدل بساز و از درآمد اولین سفارش، کارگاهت را بزرگ‌تر کن.

## اولین سفارش در شش قدم

۱. **بازی جدید** را در یک جایگاه خالی شروع کن. در پیام نیکا «قدم بعدی را نشان بده» را بزن. از تجهیزات، میز و کیس و مانیتور را با هم به قیمت ۴۴۰ دلار بخر.

۲. **میز را بچین.** وقتی جعبه رسید، روی خود جعبه بزن. با حرکت ماوس جای میز را ببین و روی یک نقطهٔ سبز کلیک کن. اگر منصرف شدی «برگرداندن بسته» را بزن. بسته تا انتخاب بعدی می‌ماند.

۳. **کیس و مانیتور را بگذار.** صبر کن نصب میز تمام شود. هر جعبه را جداگانه بردار و روی جای مجازش روی میز بگذار.

| پیام نیکا | انتخاب جای میز |
| --- | --- |
| ![پیام اول](docs/start.png) | ![انتخاب محل روی زمین](docs/place.png) |

۴. **روشن کن.** دو کابل برق و کابل تصویر را بین درگاه‌های هم‌نام وصل کن. می‌توانی دو سر هر کابل را به‌ترتیب کلیک کنی یا کابل را بکشی. دوباره رایانه را روشن کن.

۵. **روی مانیتور بزن.** در سفارش‌ها گلخانهٔ نیکا را انتخاب کن. برای بازی به تایپ دستور نیازی نداری.

۶. **مدل را آموزش بده.** با تنظیمات اولیه شروع کن. بعد از پایان آموزش، نتیجه را ببین و مدل را تحویل بده. اگر راه را گم کردی، به «خانه» برگرد و «راهنما» را بزن.

| اتصال کابل‌ها | اولین مشتری |
| --- | --- |
| ![پشت دستگاه‌ها](docs/wiring.png) | ![سفارش‌ها در ترمینال](docs/terminal.png) |

## با اولین درآمد چه بسازم؟

- **پردازنده** — برای شروع ۸ هسته، ۳٫۲ گیگاهرتز، ۷ نانومتر و سوکت A را امتحان کن. طراحی ۲۰ دلار هزینه دارد. قیمت تولید را هم پیش از ساخت ببین. پردازنده را در کیس نصب کن.
- **پایگاه داده** — مودم بخر و WAN را وصل کن. ستون بعد از `WHERE` را در درخواست پیدا کن و همان ستون را برای ایندکس انتخاب کن.
- **مرکز داده** — با ارتقای Pro میزکار گرافیکی باز می‌شود. خانه را گسترش بده، رک نصب کن، LAN را وصل کن و سرور بخر. هر سرور می‌تواند مدل‌ها را سریع‌تر آموزش دهد یا درآمد اجاره بسازد.

| چهار هسته | شانزده هسته |
| --- | --- |
| ![چهار هستهٔ بزرگ](docs/chip.png) | ![شانزده هستهٔ کوچک](docs/chip16.png) |

## Play in English

Download the [portable Windows x64 executable](https://github.com/Daronely/Silicon-Forge/releases/download/v0.4.0/SiliconForge.exe). It is unsigned and requires OpenGL 3.3. Choose English on the title screen, start in an empty slot and follow Nika’s message. Order the $440 starter kit. Click the desk box, then a highlighted spot. Once built, place the PC and monitor the same way. Power on, match both AC cables and HDMI, then boot again. Click the monitor to accept the greenhouse job, train and deliver. All commands have a button-driven path.

| Control | Action |
| --- | --- |
| Left click | Pick up a parcel, place it, select parts or connect ports |
| Right drag or Q / E | Orbit |
| Wheel / middle drag / R | Zoom / pan / reset |
| 1 to 4 on the Pro desktop | Jobs, Train, Shop, Data center |
| Esc / F11 | Back or pause / fullscreen |

### ذخیره و بازیابی · Saves

بازی خودکار ذخیره می‌شود. برای نگه‌داشتن نسخهٔ جدا، از منو در جایگاه دیگری ذخیره کن. پیش از به‌روزرسانی از پوشهٔ زیر کپی بگیر.

`%APPDATA%\Godot\app_userdata\Silicon Forge\` contains `lab.json`, `lab2.json` and `lab3.json`. Older saves keep their progress. Start a new slot for the full introduction. Delivery and construction catch up on load. Training and rent advance during play. A carried parcel returns to its box on reload.

## Development

Open `project.godot` in Godot 4.7.2 stable and press F5. Install the matching export templates for Windows. The simulation runs locally with fictional workloads and no external AI service.

```sh
godot --headless --import
godot --headless -s tests/run.gd
godot --headless -s tests/layout.gd
mkdir -p build
godot --headless --export-release Windows build/SiliconForge.exe
```

[Contributor guide](AGENTS.md) · [AI handoff](PROMPT.md) · [Story](STORY.md) · [Simulation math](docs/simulation.md)

[Godot](docs/GODOT-LICENSE.txt) · [Engine notices](https://godotengine.org/license/) · [Vazirmatn](docs/Vazirmatn-OFL.txt) · [IBM Plex Mono](docs/PlexMono-OFL.txt)
