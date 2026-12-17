# Silicon Forge · 0.2.0

[دانلود بازی برای ویندوز ۶۴ بیتی](https://github.com/Daronely/Silicon-Forge/releases/latest/download/SiliconForge.exe) · [Release notes](https://github.com/Daronely/Silicon-Forge/releases/latest) · [Simulation rules](docs/simulation.md)

![Silicon Forge menu](docs/menu.png)

## شروع بازی

بازی را اجرا کن، «بازی جدید» را بزن و یکی از سه جایگاه ذخیره را انتخاب کن. برای ادامهٔ نسخهٔ قبلی، از «بارگذاری بازی» جایگاه اول را باز کن.

۱. در خانه روی مانیتور بزن. از بین سه پیشنهاد، سفارش اول را بپذیر. برای شروع به خرید قطعه نیاز نداری.

۲. در کیس، روی قطعه‌ای که کنار آن «موجود» نوشته شده بزن. با هر نصب، جایگاه خالی بعدی انتخاب می‌شود. پس از نصب شش قطعه، برق و خنک‌کننده را وصل کن.

۳. در بخش آموزش، دقت باید به حداقل سفارش برسد و زمان پاسخ باید از سقف مجاز کمتر یا با آن برابر باشد. برای قرارداد اول تنظیمات اولیه کافی است. «شروع آموزش» و سپس «تحویل مدل» را بزن.

۴. با درآمد فروش، قطعه بخر یا آزمایشگاه را بزرگ کن. هر سرور می‌تواند برایت اجاره بگیرد یا آموزش مدل را سریع‌تر کند. برای تقسیم سرورها از «مرکز داده» استفاده کن.

![Home lab after the first expansion](docs/lab.png)

## ساخت پردازنده

برای شروع هشت هسته، فرکانس ۳٫۲ گیگاهرتز، فناوری ۷ نانومتری و سوکت A را امتحان کن. بعد از ساخت، «نمایش در کیس» را بزن و پردازنده را نصب کن. سوکت باید با مادربرد هماهنگ باشد. پیش از خرید قطعات پرمصرف، ظرفیت منبع تغذیه و خنک‌کننده را بررسی کن.

![Interactive CPU design](docs/chip.png)

## Play in English

Download SiliconForge.exe and run it on Windows x64 with OpenGL 3.3 support. This portable build is unsigned. Select **English** on the title screen. No account, backend or real machine learning is required.

Start a new game, choose a slot and click the monitor. Accept the first offer and install each owned part in order. Connect power and cooling, start training with the defaults and deliver the model. Upgrade the studio to unlock server racks, hire out capacity or assign servers to training. The third offer becomes a pro job after three sales.

| Control | Action |
| --- | --- |
| Left click | Open the monitor, tower or rack and use the panels |
| Right drag or Q / E | Orbit the camera |
| Wheel / middle drag / R | Zoom / pan / reset |
| 1 through 4 | Jobs, Train, Shop, Data center |
| Esc / F11 | Back or pause / toggle fullscreen |
| 1×, 4×, 16× during training | Change training speed |

**Save** updates the active slot. **Menu → Save as** copies the current game and switches slots. Autosaves run after actions and during training or hosting. The menu pauses both. On Windows, saves live in `%APPDATA%\Godot\app_userdata\Silicon Forge` as lab.json, lab2.json and lab3.json. Loading a v0.1 save converts slot one to schema 2. Back up the original before downgrading. Settings are separate. Fullscreen uses the desktop resolution. Windowed presets scale down when necessary to fit the available display.

## Development

Open project.godot in Godot 4.7.2 stable and press F5. Install matching official export templates for Windows builds.

```sh
godot --headless --import
godot --headless -s tests/run.gd
godot --headless -s tests/layout.gd
mkdir -p build
godot --headless --export-release Windows build/SiliconForge.exe
```

This version features a single expandable room, two racks, four rentable server slots and three fictional AI tasks. Nothing runs while the game is closed. The Windows executable was smoke-tested under Wine on Linux.

Built with [Godot Engine](docs/GODOT-LICENSE.txt) and [Vazirmatn](docs/Vazirmatn-OFL.txt). See [engine and bundled library notices](https://godotengine.org/license/).
