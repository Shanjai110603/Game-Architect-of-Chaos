import 'dart:math';
import 'puzzle_engine.dart';
import 'modifiers.dart';

class Match3Engine implements PuzzleEngine {
  final int rows;
  final int cols;
  final int colors;
  late List<List<int>> grid;
  late List<List<TileModifier>> modifiers;
  final Random _random = Random();
  Function(int)? onMatch;

  Match3Engine({this.rows = 8, this.cols = 8, this.colors = 5, this.onMatch}) {
    initialize();
  }

  @override
  void initialize() {
    grid = List.generate(
      rows,
      (_) => List.generate(cols, (_) => _random.nextInt(colors) + 1),
    );
    modifiers = List.generate(
      rows,
      (_) => List.generate(cols, (_) => TileModifier()),
    );
    // Ensure no immediate matches on initialization
    while (hasMatches()) {
      clearMatches();
      dropTiles();
    }
  }

  bool swap(int r1, int c1, int r2, int c2) {
    if ((r1 - r2).abs() + (c1 - c2).abs() != 1) return false;

    int gem1 = grid[r1][c1];
    int gem2 = grid[r2][c2];

    // Special Combinations
    if ((gem1 == kLightning && !isSpecial(gem2)) ||
        (gem2 == kLightning && !isSpecial(gem1))) {
      int targetColor = !isSpecial(gem1) ? gem1 : gem2;
      _sweepColor(targetColor);
      grid[r1][c1] = 0;
      grid[r2][c2] = 0;
      if (onMatch != null) onMatch!(10); // Arbitrary large energy burst
      return true;
    } else if (gem1 == kLightning && gem2 == kLightning) {
      _sweepBoard();
      grid[r1][c1] = 0;
      grid[r2][c2] = 0;
      if (onMatch != null) onMatch!(30);
      return true;
    }

    int temp = grid[r1][c1];
    grid[r1][c1] = grid[r2][c2];
    grid[r2][c2] = temp;

    if (!hasMatches()) {
      // Revert swap if no match
      int tempRevert = grid[r1][c1];
      grid[r1][c1] = grid[r2][c2];
      grid[r2][c2] = tempRevert;
      return false; // Swap failed
    }
    return true; // Swap succeeded, matches exist
  }

  void _sweepColor(int color) {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c] == color) {
          grid[r][c] = 0;
        }
      }
    }
  }

  void _sweepBoard() {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        grid[r][c] = 0;
      }
    }
  }

  /// Special gem codes: 100=bomb, 101=rocket, 102=lightning
  static const int kBomb = 100;
  static const int kRocket = 101;
  static const int kLightning = 102;

  bool isSpecial(int v) => v >= 100;

  bool hasMatches() {
    List<List<bool>> matchGrid = _findMatches();
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (matchGrid[r][c]) return true;
      }
    }
    return false;
  }

  List<List<bool>> _findMatches() {
    List<List<bool>> matchGrid = List.generate(
      rows,
      (_) => List.filled(cols, false),
    );

    // Horizontal matches
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols - 2; c++) {
        if (grid[r][c] != 0 &&
            grid[r][c] == grid[r][c + 1] &&
            grid[r][c] == grid[r][c + 2]) {
          matchGrid[r][c] = true;
          matchGrid[r][c + 1] = true;
          matchGrid[r][c + 2] = true;
        }
      }
    }

    // Vertical matches
    for (int c = 0; c < cols; c++) {
      for (int r = 0; r < rows - 2; r++) {
        if (grid[r][c] != 0 &&
            grid[r][c] == grid[r + 1][c] &&
            grid[r][c] == grid[r + 2][c]) {
          matchGrid[r][c] = true;
          matchGrid[r + 1][c] = true;
          matchGrid[r + 2][c] = true;
        }
      }
    }
    return matchGrid;
  }

  int clearMatches() {
    int count = 0;
    List<List<bool>> matchGrid = _findMatches();

    // Size analysis: find match groups to spawn specials
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (matchGrid[r][c]) {
          // Count horizontal run
          int hRun = 0;
          for (int k = c; k < cols && matchGrid[r][k]; k++) {
            hRun++;
          }
          // Count vertical run
          int vRun = 0;
          for (int k = r; k < rows && matchGrid[k][c]; k++) {
            vRun++;
          }

          // Spawn special gems GDD §11
          if (hRun >= 5 || vRun >= 5) {
            grid[r][c] = kLightning; // Lightning
          } else if (hRun == 4 || vRun == 4) {
            grid[r][c] = kRocket; // Rocket
          }
          // (L/T shapes stay as normals; bomb spawned by engine on clear)
        }
      }
    }

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (matchGrid[r][c] && !isSpecial(grid[r][c])) {
          grid[r][c] = 0;
          count++;
        } else if (matchGrid[r][c] && isSpecial(grid[r][c])) {
          // Special tile activates, then clears on the next pass
          count++;
        }
      }
    }
    return count;
  }

  void dropTiles() {
    for (int c = 0; c < cols; c++) {
      int emptySpots = 0;
      for (int r = rows - 1; r >= 0; r--) {
        if (grid[r][c] == 0) {
          emptySpots++;
        } else if (emptySpots > 0) {
          grid[r + emptySpots][c] = grid[r][c];
          grid[r][c] = 0;
        }
      }
      for (int r = 0; r < emptySpots; r++) {
        grid[r][c] = _random.nextInt(colors) + 1;
      }
    }
  }

  @override
  void checkMatches() {
    int totalMatchesThisTurn = 0;
    while (hasMatches()) {
      int cleared = clearMatches();
      totalMatchesThisTurn += cleared;
      dropTiles();
    }
    if (totalMatchesThisTurn > 0 && onMatch != null) {
      onMatch!(totalMatchesThisTurn);
    }
  }

  @override
  void dispose() {}
}
