# Continue Silicon Forge

Use this brief when picking up the project. Read [AGENTS.md](AGENTS.md), [the player guide](README.md), [the story](STORY.md) and [simulation rules](docs/simulation.md). Check the current branch, uncommitted work and latest release. The baseline described here is v0.6.0. Follow the user's current task and preserve unrelated changes.

## What the player should experience

You are maintaining an original single-player 3D game in Godot 4.7.2 and typed GDScript. The owner speaks Persian. Keep Persian and English equally playable. A young first-time player should be able to complete a sale with a mouse and no knowledge of hardware, command syntax or machine learning. All workloads are simulated locally.

Walk through a fresh slot before changing onboarding. Nika asks for a forecast. Buy the $440 kit from $750. Pick up the delivered desk, choose a marked location and wait for construction. Place the case and monitor. Attempt power, match two AC leads and HDMI, boot and accept the greenhouse job. Train, check both targets and deliver. A player can skip guidance and choose a different customer. The first OS is monochrome. Pro unlocks a desktop. Wi-Fi enables database work. Rooms and racks enable a choice between rent and training capacity.

## Campaign and audio

Keep the 24 bit indices in campaign.gd stable. Chapter changes award their bonus once. Story offers use Campaign.special alongside the regular inbox. Validate story conditions in Business, including at early stop. Add a complete run to tests/campaign.gd for any new contract. Difficulty and mission state belong to the slot. Music volume belongs to preferences.gd. Preserve docs/MUSIC.txt and the accessible click alternative to dragging in trace_board.gd. Keep the live chart and projected accuracy in learning_curve.gd consistent with Training.evaluate.

Keep mission instructions visible through all chapters. Tutorial.next_step and Main.guide_text provide the current action. Preserve drawer pause and resume. Use Business.accept for both inbox interfaces, Campaign.gate for hardware and quotas, and Business.start and sell for revalidation. Keep commissions in save files. Confirm both gameplay and scripted checks for the three-stage Bench in scripts/bench.gd. Verify a weak rig cannot proceed even after a reload or hardware change. Ensure a low-cash player can recover without unlimited stockpiling.

## Where to work

| Area | Files under scripts/ | Responsibility |
| --- | --- | --- |
| Simulation | business.gd, hardware.gd, training.gd, database.gd | Money, installed parts, compatibility, model runs and queries |
| Room | site.gd, world.gd, patch_bay.gd | Timers and valid positions, 3D geometry and picking, cable interaction |
| Navigation | main.gd, interface.gd, tutorial.gd | Routes, shared controls, localized next action |
| Monitor | terminal_view.gd, console.gd | Button path and simulated commands |
| Persistence | save.gd, preferences.gd | Three game slots and independent display/language settings |

## Rules that protect existing players

- Keep the simulation runnable without a scene tree. Validate purchases and state transitions in the model. Have buttons and shell commands use the same rules. Never run player input as host commands.
- Charge once at order time. A delivered parcel stays BOXED while carried. A valid click starts building. Cancel and reload must leave the paid parcel available. Keep preview markers, picking and final world positions aligned with Site anchors. Extensions start construction directly.
- Keep resource IDs, Site item order and port indices stable. Schema 3 reads older saves. Default optional fields for old saves and test round trips. Delivery and building can catch up on load. Training and rent use play time. Keep tests away from real slots.
- Show exactly the selected core count. Fill the die with 2×2, 4×2, 4×3 or 4×4 cores. Keep socket, heat, power, price and unlock checks consistent with the preview.
- Give each screen one clear next action, a way back and a route home. Explain a failure with a specific repair. Check RTL text, English, numbers, port codes and long labels at small resolutions. Preserve optional keyboard controls.
- Keep art original. Use assets/forge.svg and assets/forge.ico for branding. Never commit credentials, save files, build output or editor caches.

## Make one improvement at a time

Reproduce the problem, define what a player should see, add a regression check, make the smallest coherent change and play through it. For example, test that cancelling a desk placement leaves the cash unchanged, then save, reload and place it on a different marker. For a new story beat, check STORY.md and mark proposals clearly until shipped.

Run from the repository root with matching Windows and Linux templates and dpkg-deb available.

```sh
godot --headless --import
godot --headless -s tests/run.gd
godot --headless -s tests/layout.gd
git diff --check
godot --headless -s tests/campaign.gd
./tools/release.sh
```

Inspect logs for script errors. Smoke-test a fresh slot, an old save, an interrupted delivery, Esc, the guide, a first sale, fullscreen and both languages. Check the exported executable and its icon. Say which platform you actually tested. Refresh screenshots and docs when the flow changes. For a requested release, match the project version and tag, attach the embedded Windows EXE and Debian amd64 package, SHA-256 list and third-party notices and verify the published asset digest. Report changes, tests and remaining limitations in Persian.
