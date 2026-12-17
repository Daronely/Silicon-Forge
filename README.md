# Silicon Forge

Build a computer on your workbench, train a simulated model and sell it to your first client. Spend the proceeds on a larger studio or fabricate a more efficient processor.

[Download the Windows x64 game](https://github.com/Daronely/Silicon-Forge/releases/latest/download/SiliconForge.exe) · [Release notes](https://github.com/Daronely/Silicon-Forge/releases/latest) · [Simulation rules](docs/simulation.md)

![A fully assembled starter rig in the home laboratory](docs/lab.png)

## First delivery

1. Run SiliconForge.exe on Windows x64 with OpenGL 3.3 support. The portable build is unsigned. No separate data pack or account is required.
2. Accept the brief. Select the owned part six times to fit the starter kit in order. Alternatively click a pad on the desk to choose a slot.
3. Connect power and cooling. The default settings meet the first client's targets. Start training and deliver the finished model.
4. Expand the lab to unlock Eco and X fabrication. New sockets need a matching CPU. Fit a stronger power supply and cooler before running a high-power GPU. Return to Brief for the next client.

| Control | Action |
| --- | --- |
| Left click | Select slots, fit parts and operate panels |
| Right drag or Q / E | Orbit the camera |
| Wheel / middle drag / R | Zoom / pan / reset |
| 1 through 4 | Brief, Rig, Train, Lab |
| 1×, 4×, 16× during training | Change simulation speed |

Progress saves after actions and every second during training. Restart to resume. On Windows the save is in `%APPDATA%\Godot\app_userdata\Silicon Forge\lab.json`. Move the file elsewhere while the game is closed to start over.

## Development

Open project.godot in Godot 4.7.2 stable and press F5. For command line builds install the matching official export templates first.

```sh
godot --headless --import
godot --headless -s tests/run.gd
mkdir -p build
godot --headless --export-release Windows build/SiliconForge.exe
```

This first playable version has one room, two expansions, six rotating clients and three simulated tasks. Fabrication uses preset designs. One local save is supported. Training pauses while closed. Performance is fictional. Graphics use the compatibility renderer and require no dedicated GPU for computation.

Built with [Godot Engine](docs/GODOT-LICENSE.txt). See [engine and bundled library notices](https://godotengine.org/license/).
