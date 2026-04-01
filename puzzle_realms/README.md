# Puzzle Realms: Architects of Chaos

A Flutter and Flame engine hybrid puzzle strategy RPG.

## Project Structure
- `lib/game/` - Core Flame Game engine logic
- `lib/puzzles/` - Puzzle engines (Block, Match-3, Bubble, Sudoku)
- `lib/combat/` - Tactical grid combat system
- `lib/map/` - Dice and map progression mechanics
- `lib/rpg/` - RPG characters, equipment, and level progression
- `lib/ui/` - Flutter widget overlays and menus

## How to Build for Android

1. Ensure you have the Android toolchain installed and a device/emulator running.
2. From the root of the project `puzzle_realms/`, run:
   ```bash
   flutter build apk
   ```
3. To build an app bundle for the Play Store context, run:
   ```bash
   flutter build appbundle
   ```
4. Find the generated APK at:
   `build/app/outputs/flutter-apk/app-release.apk`
