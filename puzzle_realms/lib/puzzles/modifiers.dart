// Represents a modifier attached to a puzzle tile
enum ModifierType {
  none,
  frozen,
  burning,
  voided, // Empty space that can't be matched
  locked, // Sudoku lock or unbreakable block
}

class TileModifier {
  ModifierType type;
  int turnDuration; // How long it lasts, if -1 it's permanent

  TileModifier({this.type = ModifierType.none, this.turnDuration = -1});

  void decrementTurn() {
    if (turnDuration > 0) {
      turnDuration--;
      if (turnDuration == 0) {
        type = ModifierType.none;
      }
    }
  }

  bool get isInteractable {
    return type != ModifierType.frozen && type != ModifierType.locked;
  }
}
