import 'combat_unit.dart';

class CombatGrid {
  final int rows;
  final int cols;
  late List<CombatUnit> units;

  CombatGrid({this.rows = 8, this.cols = 8}) {
    units = [];
  }

  void addUnit(CombatUnit unit) {
    units.add(unit);
  }

  void moveUnit(CombatUnit unit, int newRow, int newCol) {
    if (newRow >= 0 && newRow < rows && newCol >= 0 && newCol < cols) {
      unit.row = newRow;
      unit.col = newCol;
    }
  }

  CombatUnit? getUnitAt(int row, int col) {
    for (var u in units) {
      if (u.row == row && u.col == col) return u;
    }
    return null;
  }
}
