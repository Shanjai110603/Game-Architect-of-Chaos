# 🎮 Game-Architect of Chaos: Puzzle Realms

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)
![Flame Engine](https://img.shields.io/badge/Flame-Engine-orange?style=for-the-badge)

A high-fidelity **Flutter and Flame Engine** hybrid puzzle strategy RPG. Embark on an epic journey through the Puzzle Realms, where your tactical skills and puzzle-solving prowess determine the fate of the architecture of chaos.

## 🌟 Features

- **Hybrid Gameplay**: A unique blend of deep RPG mechanics and fast-paced puzzle action.
- **Multiple Puzzle Engines**:
  - 🧩 **Block Puzzle**: Strategic placement and clearing.
  - 💎 **Match-3**: Classic combo-driven combat.
  - 🫧 **Bubble Engine**: Precise shooting and matching.
  - 🔢 **Sudoku**: Logic-based challenges for tactical advantages.
- **Tactical Grid Combat**: Turn-based battles that utilize puzzle results to trigger abilities.
- **RPG Progression**: Level up heroes, manage equipment, and explore a vast map.

## 🏗️ Project Structure

The project is organized into modular components for scalability:

- [`puzzle_realms/lib/game/`](./puzzle_realms/lib/game/) - Core Flame Game engine logic.
- [`puzzle_realms/lib/puzzles/`](./puzzle_realms/lib/puzzles/) - Specialized puzzle engines.
- [`puzzle_realms/lib/combat/`](./puzzle_realms/lib/combat/) - Tactical grid combat system.
- [`puzzle_realms/lib/map/`](./puzzle_realms/lib/map/) - Map progression and dice mechanics.
- [`puzzle_realms/lib/rpg/`](./puzzle_realms/lib/rpg/) - Character stats, equipment, and leveling.
- [`puzzle_realms/lib/ui/`](./puzzle_realms/lib/ui/) - Sleek Flutter overlays and menus.

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.10.7 or later)
- Android Studio / VS Code with Flutter extensions
- Android/iOS Emulator or physical device

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/Shanjai110603/Game-Architect-of-Chaos.git
   ```

2. **Navigate to the project directory**:
   ```bash
   cd Game-Architect-of-Chaos/puzzle_realms
   ```

3. **Get dependencies**:
   ```bash
   flutter pub get
   ```

4. **Run the app**:
   ```bash
   flutter run
   ```

## 📦 Building for Release

To build the project for Android:

```bash
cd puzzle_realms
flutter build apk --release
```

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev/)
- **Game Engine**: [Flame](https://flame-engine.org/)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Local Storage**: [sqflite](https://pub.dev/packages/sqflite) & [shared_preferences](https://pub.dev/packages/shared_preferences)
- **Ads**: [Google Mobile Ads](https://pub.dev/packages/google_mobile_ads)

---

Developed with ❤️ by [Shanjai](https://github.com/Shanjai110603)
