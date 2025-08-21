# TurboRush

**TurboRush** is a 3D arcade-leaning racing game built in C++ with Unreal Engine 5.4+ and 
Chaos Vehicles. This project is configured for macOS development using Xcode.

## Features
- **Vehicle Classes:** Cars (4-wheel) and Motorbikes (2-wheel).
- **Game Modes:** Single-player (Quick Race, Time Trial), Split-Screen (2P), and basic Online 
Listen-Server.
- **Platforms:** macOS (and easily portable to Windows/Linux).

## Getting Started on macOS
1.  Clone the repository.
2.  **CRITICAL:** Open `Build/Mac/GenerateProjectFiles.command` and `Build/Mac/Build.command` 
in a text editor and update the `UE_ENGINE_PATH` variable to point to your Unreal Engine 
5.4 installation.
3.  Double-click on `Build/Mac/GenerateProjectFiles.command` (or run it from the terminal) to 
generate the Xcode workspace.
4.  Open the newly created `TurboRush.xcworkspace` in Xcode to compile and run the project.
5.  To create a standalone app, run the `Build/Mac/Build.command` script.
