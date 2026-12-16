# VoxelWild

A first-person voxel survival sandbox prototype built with Godot 4.8 Stable. The project uses the Compatibility renderer for broad mobile support.

## Android build

GitHub Actions exports a debug APK for:
- Android 7.0 and newer (minimum API level 24).
- 32-bit ARM devices (armeabi-v7a).
- 64-bit ARM devices (arm64-v8a).

The Android export uses the Gradle template so the minimum Android API level is explicitly set to 24. The CI workflow checks the APK manifest and confirms that both 32-bit and 64-bit ARM native-library folders are present before uploading the artifact.

## Current prototype
- Procedurally assembled block terrain, trees, two small houses, windows and water.
- First-person movement and mobile-first touch controls with separate left movement and right look joysticks.
- Dedicated touch buttons for jump, mining, block placement, door/window interaction and petting; an eight-slot block hotbar.
- Day/night lighting cycle and torch blocks with warm OmniLight3D illumination.
- Peaceful cows, pigs and sheep with simple wandering; aiming at an animal makes it pause.
- A dedicated centered third arm and palm appear during petting. The palm stays visually fixed while the player's body rocks gently; the pet action is labelled exactly `"питомец"`.
- Animals stop when aimed at and remain still while being petted; animals spawn at the actual generated ground height.

## Run
1. Install Godot 4.8 Stable or newer.
2. Import this folder using **Import** in the Godot Project Manager.
3. Open `project.godot` and press F6/F5.

Desktop: WASD, mouse, Space, left click to break, right click to place. Press Escape to release the mouse.
Mobile: left-side touch-drag moves, right-side touch-drag looks; use the on-screen buttons.

## Known prototype limitations
This is a first playable foundation, not a finished commercial game. It uses placeholder block geometry and simple animal AI. Crafting, persistent save/load, sound, detailed animal animation, proper chunk meshing and device-by-device performance validation are not implemented yet.
