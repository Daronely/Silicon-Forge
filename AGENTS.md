# Working on Silicon Forge

Read [PROMPT.md](PROMPT.md) for the development loop and [STORY.md](STORY.md) for narrative constraints. TerminalView builds the monitor UI. Keep its button path playable without shell input.

Use Godot 4.7.2 and typed GDScript. Keep scenes and editable resources in text format. Commit script UIDs and import settings. Exclude build output, credentials and .godot caches.

- scripts/part.gd describes resources/part0.tres through part11.tres. Keep slot order stable because saves reference numeric IDs.
- Hardware handles compatibility and fabricated variants. Training is deterministic. Business owns the economy and run state. These classes must run without a scene tree.
- Save writes JSON schema 3 and migrates 1 and 2. Keep Site item IDs and port indices stable. Site tracks orders, installation and wiring. ForgeConsole interprets game commands only. Preferences stores display and language settings separately. Add migrations and round-trip tests when changing fields.
- World builds the 3D scene and emits slot selections. Interface provides shared bilingual controls. Main binds the HUD and simulation. Tutorial supplies context-sensitive instructions.

Run `godot --headless --import` followed by `godot --headless -s tests/run.gd`. Run `godot --headless -s tests/layout.gd` in both-language layout checks. Check output for script errors. Tests use a separate save. For visual changes run the game and check camera controls and all four panels at 1280 × 800. Follow README.md for export.

Every release from 0.5 onward ships both Windows x64 and Debian amd64. Run tools/release.sh with matching Godot templates, check logs, then smoke-test both artifacts. Attach SiliconForge.exe, SiliconForge-amd64.deb, SHA256SUMS.txt and docs/*.txt to the same release. Verify both remote digests. Preserve the music attribution when distributing the game.
