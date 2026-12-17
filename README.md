# Silicon Forge

**از یک اتاق خالی تا مرکز داده** · A bilingual 3D computer-building and data center sim

[دانلود مستقیم برای ویندوز ۶۴ بیتی](https://github.com/Daronely/Silicon-Forge/releases/download/v0.6.0/SiliconForge.exe) · [لینوکس Debian و Ubuntu نسخهٔ amd64](https://github.com/Daronely/Silicon-Forge/releases/download/v0.6.0/SiliconForge-amd64.deb) · [یادداشت انتشار و SHA-256](https://github.com/Daronely/Silicon-Forge/releases/tag/v0.6.0) · [English](#play-in-english) · [داستان](STORY.md) · [راهنمای توسعه با هوش مصنوعی](PROMPT.md)

![منوی فارسی سیلیکون فورج](docs/menu.png)

نیکا برای گلخانه‌اش یک سؤال دارد. هفتهٔ بعد چند گلدان ارکیده لازم دارد؟ تو ۷۵۰ دلار پول داری و حتی یک میز هم نداری. اولین رایانه‌ات را سر هم کن، با داده‌های فروش یک مدل بساز و از درآمد اولین سفارش، کارگاهت را بزرگ‌تر کن.

## راهنمای بازی و منوی سریع

بالای صفحه همیشه هدف فعلی را می‌بینی. «مأموریت» فهرست فصل‌ها و شرایط قرارداد را نشان می‌دهد. «قدم بعدی» در خانه تو را به بخش مربوط می‌برد. از منوی سه‌خط برای خرید، طراحی پردازنده، باز کردن کیس، ذخیره و بازگشت به منوی اصلی استفاده کن. اگر نکته‌ها را پنهان کردی، از همان منو «نمایش نکته‌ها» را بزن.

| خانه و هدف فعلی | منوی سریع |
| --- | --- |
| ![خانه](docs/home.png) | ![منوی سه‌خط](docs/drawer.png) |

## اولین سفارش در شش قدم

۱. **بازی جدید** را در یک جایگاه خالی شروع کن. در پیام نیکا «قدم بعدی را نشان بده» را بزن. از تجهیزات، میز و کیس و مانیتور را با هم به قیمت ۴۴۰ دلار بخر.

۲. **میز را بچین.** وقتی جعبه رسید، روی خود جعبه بزن. با حرکت ماوس جای میز را ببین و روی یک نقطهٔ سبز کلیک کن. اگر منصرف شدی «برگرداندن بسته» را بزن. بسته تا انتخاب بعدی می‌ماند.

۳. **کیس و مانیتور را بگذار.** صبر کن نصب میز تمام شود. هر جعبه را جداگانه بردار و روی جای مجازش روی میز بگذار.

| پیام نیکا | انتخاب جای میز |
| --- | --- |
| ![پیام اول](docs/start.png) | ![انتخاب محل روی زمین](docs/place.png) |

۴. **روشن کن.** دو کابل برق و کابل تصویر را بین درگاه‌های هم‌نام وصل کن. می‌توانی دو سر هر کابل را به‌ترتیب کلیک کنی یا کابل را بکشی. دوباره رایانه را روشن کن.

۵. **روی مانیتور بزن.** در سفارش‌ها گلخانهٔ نیکا را انتخاب کن. برای بازی به تایپ دستور نیازی نداری.

۶. **مدل را آموزش بده.** با تنظیمات اولیه شروع کن. بعد از پایان آموزش، نتیجه را ببین و مدل را تحویل بده. اگر راه را گم کردی، به «خانه» برگرد و «قدم بعدی» را بزن.

| اتصال کابل‌ها | اولین مشتری |
| --- | --- |
| ![پشت دستگاه‌ها](docs/wiring.png) | ![سفارش‌ها در ترمینال](docs/terminal.png) |

## مسیر داستان در نسخهٔ ۰٫۶

از بالای صفحه «مأموریت» را باز کن و «ادامهٔ مأموریت» را بزن. در بازی جدید می‌توانی سختی را انتخاب کنی. در حالت آسان خرابی فن غیرفعال است.

| فصل | اتفاق اصلی | جایزه |
| --- | --- | --- |
| اتاق خالی | رایانه را روشن کن، به نیکا کمک کن و پس از ارتقا فروش دوم را انجام بده | فروشگاه قطعات |
| کارگاه | مصرف و گرما را کنترل کن، پردازنده بساز و سفارش‌های گلخانه را ایندکس کن | ۱۵۰ دلار |
| استارتاپ | ایراد قطعات کارخانهٔ وِلا را از روی عکس پیدا کن | ۳۰۰ دلار |
| مرکز داده | شبکه را بساز و سرورها را بین آموزش و اجاره تقسیم کن | ۵۰۰ دلار |
| امپراتوری سیلیکون | در محدودیت ۲۲۰ وات رقابت کن و آزمون آخر را ببر | رتبهٔ اول و بازی آزاد |

| پیام نیکا و مأموریت‌های کارگاه | مدار فن |
| --- | --- |
| ![دفتر مأموریت](docs/missions.png) | ![مسیر مدار](docs/trace.png) |

در میزکار حرفه‌ای نمودار دقت را ببین. با افت دقت می‌توانی از آخرین دور زوج کامل‌شده استفاده کنی. هزینهٔ آزمایش از قبل پرداخت شده. اگر فن کند شد، نقطه‌های ۱ تا ۶ مدار را به‌ترتیب وصل کن تا سرعت دو برابر شود. اگر پولت کم شد از صفحهٔ مأموریت‌ها مدار تعمیر کن و ۴۵ دلار بگیر.

![نمودار آموزش، محدودیت فن و توقف زودهنگام](docs/inference.png)

## محدودیت فروش و آزمون زیر بار

در فصل اول سفارش نیکا و یک فروش دیگر داری. برای سفارش دوم، سیستم Pro را از بخش گسترش خانه بخر و ۲۴ گیگابایت رم نصب کن. در هر فصل بعدی یک فروش عادی در کنار قراردادهای داستانی در دسترس است. پیشنهادها انتخاب‌های جایگزین‌اند. با پس دادن سفارش بدون فروش، سهمیه‌ات نمی‌سوزد.

پول به‌تنهایی درِ مرحله را باز نمی‌کند. در صفحهٔ مأموریت، عدد اول توان و حافظهٔ فعلی توست و عدد دوم حداقل لازم. روی «ارتقای سیستم» بزن و قطعه را داخل کیس نصب کن. برای قرارداد Relay و آزمون نهایی، سرعت پردازش و فن را در سه سطح بار تنظیم کن. وقتی هر سه عدد سبز شد، ۱٫۶ ثانیه صبر کن.

| مقایسهٔ سیستم با قرارداد | آزمون زیر بار |
| --- | --- |
| ![شرایط قرارداد](docs/requirements.png) | ![کنترل سرعت و فن](docs/bench.png) |

در هر فصل سقف کل درآمد اجاره ۲۴۰ دلار و سقف تعداد ایندکس‌های پولی ۳ واحد بیشتر می‌شود. سهم استفاده‌نشدهٔ این دو به فصل بعد می‌رسد. پس از بردن آزمون نهایی محدودیت‌ها برداشته می‌شوند.

## با اولین درآمد چه بسازم؟

- **پردازنده** — برای شروع ۸ هسته، ۳٫۲ گیگاهرتز، ۷ نانومتر و سوکت A را امتحان کن. طراحی ۲۰ دلار هزینه دارد. قیمت تولید را هم پیش از ساخت ببین. پردازنده را در کیس نصب کن.
- **پایگاه داده** — مودم بخر و WAN را وصل کن. ستون بعد از `WHERE` را در درخواست پیدا کن و همان ستون را برای ایندکس انتخاب کن.
- **مرکز داده** — با ارتقای Pro میزکار گرافیکی باز می‌شود. خانه را گسترش بده، رک نصب کن، LAN را وصل کن و سرور بخر. هر سرور می‌تواند مدل‌ها را سریع‌تر آموزش دهد یا درآمد اجاره بسازد.

| چهار هسته | شانزده هسته |
| --- | --- |
| ![چهار هستهٔ بزرگ](docs/chip.png) | ![شانزده هستهٔ کوچک](docs/chip16.png) |

## Linux · Debian / Ubuntu amd64

[Download the amd64 package](https://github.com/Daronely/Silicon-Forge/releases/download/v0.6.0/SiliconForge-amd64.deb). From the download directory run the following command, then launch Silicon Forge from Games.

```sh
sudo apt install ./SiliconForge-amd64.deb
```

Linux saves default to `~/.local/share/godot/app_userdata/Silicon Forge/`. Use a recent x86-64 distribution with OpenGL 3.3.

## Play in English

Download the [portable Windows x64 executable](https://github.com/Daronely/Silicon-Forge/releases/download/v0.6.0/SiliconForge.exe). It is unsigned and requires OpenGL 3.3. Choose English on the title screen, start in an empty slot and follow Nika’s message. Order the $440 starter kit. Click the desk box, then a highlighted spot. Once built, place the PC and monitor the same way. Power on, match both AC cables and HDMI, then boot again. Click the monitor to accept the greenhouse job, train and deliver. Open the chapter log to follow 24 objectives. Use the three-line menu for equipment, CPU design, hints, saving and the main menu. After the opening pair, each story chapter permits one regular inbox sale alongside story contracts. Install the required hardware before accepting. For Relay and the final benchmark, balance the clock and fan through three load stages. Sandbox removes campaign quotas. Choose a difficulty per save. Use the fan puzzle to boost training, watch the accuracy curve on the Pro desktop and stop on an even epoch before accuracy falls. Low on cash? Look for a $45 circuit repair in Missions. After the final benchmark, your lab stays playable in Sandbox.

**Soundtrack** · [Retroracing Nightlife](https://opengameart.org/content/retroracing-nightlife) by Bogart VGM, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Converted to Ogg Vorbis with short fades for looping. Settings has an independent music slider and master volume.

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

Open `project.godot` in Godot 4.7.2 stable and press F5. Install the matching Linux and Windows export templates. On a Debian-based build host with dpkg-deb and Bash, run the full test suite and build both artifacts with one command.

```sh
./tools/release.sh
```

The simulation runs locally with fictional workloads and no external AI service. Build outputs and SHA-256 checksums go to `build/`.

[Contributor guide](AGENTS.md) · [AI handoff](PROMPT.md) · [Story](STORY.md) · [Simulation math](docs/simulation.md)

[Godot](docs/GODOT-LICENSE.txt) · [Engine notices](https://godotengine.org/license/) · [Vazirmatn](docs/Vazirmatn-OFL.txt) · [IBM Plex Mono](docs/PlexMono-OFL.txt)
