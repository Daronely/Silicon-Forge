# Working on Silicon Forge

Use Godot 4.7.2 and typed GDScript. Keep scenes and editable resources in text format. Commit script UIDs and import settings. Exclude build output, credentials and .godot caches.

- scripts/part.gd describes resources/part0.tres through part11.tres. Keep slot order stable because saves reference numeric IDs.
- Hardware handles compatibility and fabricated variants. Training is deterministic. Business owns the economy and run state. These classes must run without a scene tree.
- Save owns JSON schema 1. Add migrations and round-trip tests when changing fields.
- World builds the 3D scene and emits slot selections. Main binds the HUD and simulation. Tutorial supplies context-sensitive instructions.

Run `godot --headless --import` followed by `godot --headless -s tests/run.gd`. Check output for script errors. Tests use a separate save. For visual changes run the game and check camera controls and all four panels at 1280 × 800. Follow README.md for export.
