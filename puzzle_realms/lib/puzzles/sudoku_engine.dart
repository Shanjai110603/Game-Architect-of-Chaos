import 'puzzle_engine.dart';
import 'dart:math';

/// A simplified 6x6 Sudoku engine
class SudokuEngine implements PuzzleEngine {
  final int rows = 6;
  final int cols = 6;

  // 0 means empty. Value is 1-6.
  late List<List<int>> grid;
  // Indicates if a cell was part of the initial puzzle (unmodifiable)
  late List<List<bool>> locked;

  Function(int)? onMatch;
  final Random _random = Random();

  SudokuEngine({this.onMatch}) {
    initialize();
  }

  @override
  void initialize() {
    grid = List.generate(rows, (_) => List.filled(cols, 0));
    locked = List.generate(rows, (_) => List.filled(cols, false));
    _generatePuzzle();
  }

  void _generatePuzzle() {
    // Generate a valid 6x6 completed grid first
    _solveGrid(0, 0);

    // Punch out holes to make it a puzzle. For a quick mobile RPG, leave ~15 clues out of 36.
    int holesToPunch = 21;
    while (holesToPunch > 0) {
      int r = _random.nextInt(rows);
      int c = _random.nextInt(cols);
      if (grid[r][c] != 0) {
        grid[r][c] = 0;
        holesToPunch--;
      }
    }

    // Lock the remaining clues
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c] != 0) {
          locked[r][c] = true;
        }
      }
    }
  }

  bool _solveGrid(int row, int col) {
    if (row == rows) return true;

    int nextRow = col == cols - 1 ? row + 1 : row;
    int nextCol = col == cols - 1 ? 0 : col + 1;

    if (grid[row][col] != 0) {
      return _solveGrid(nextRow, nextCol);
    }

    List<int> numbers = [1, 2, 3, 4, 5, 6];
    numbers.shuffle(_random);

    for (int num in numbers) {
      if (_isValidPlacement(row, col, num)) {
        grid[row][col] = num;
        if (_solveGrid(nextRow, nextCol)) return true;
        grid[row][col] = 0; // backtrack
      }
    }
    return false;
  }

  bool _isValidPlacement(int r, int c, int num) {
    // Check row
    for (int i = 0; i < cols; i++) {
      if (grid[r][i] == num) return false;
    }
    // Check col
    for (int i = 0; i < rows; i++) {
      if (grid[i][c] == num) return false;
    }
    // Check 2x3 block
    int br = (r ~/ 2) * 2;
    int bc = (c ~/ 3) * 3;
    for (int i = 0; i < 2; i++) {
      for (int j = 0; j < 3; j++) {
        if (grid[br + i][bc + j] == num) return false;
      }
    }
    return true;
  }

  /// Player attempts to place a number
  bool placeNumber(int r, int c, int num) {
    if (locked[r][c]) return false;

    // We allow them to place it even if it's wrong, but we only reward if it completes a valid section
    grid[r][c] = num;
    checkMatches();
    return true;
  }

  @override
  void checkMatches() {
    int totalSetsCompleted = 0;

    // We will clear blocks/rows/cols that are 100% full and valid
    List<List<int>> cellsToClear = [];

    // Check rows
    for (int r = 0; r < rows; r++) {
      if (_isRowFullAndValid(r)) {
        totalSetsCompleted++;
        for (int c = 0; c < cols; c++) {
          if (!locked[r][c]) cellsToClear.add([r, c]);
        }
      }
    }

    // Check cols
    for (int c = 0; c < cols; c++) {
      if (_isColFullAndValid(c)) {
        totalSetsCompleted++;
        for (int r = 0; r < rows; r++) {
          if (!locked[r][c]) cellsToClear.add([r, c]);
        }
      }
    }

    // Check blocks
    for (int br = 0; br < rows; br += 2) {
      for (int bc = 0; bc < cols; bc += 3) {
        if (_isBlockFullAndValid(br, bc)) {
          totalSetsCompleted++;
          for (int i = 0; i < 2; i++) {
            for (int j = 0; j < 3; j++) {
              if (!locked[br + i][bc + j]) cellsToClear.add([br + i, bc + j]);
            }
          }
        }
      }
    }

    // Clear the completed cells so they can be played again
    for (var cell in cellsToClear) {
      grid[cell[0]][cell[1]] = 0;
    }

    if (totalSetsCompleted > 0 && onMatch != null) {
      // 10 energy per completed set
      onMatch!(totalSetsCompleted * 10);
    }
  }

  bool _isRowFullAndValid(int r) {
    Set<int> seen = {};
    for (int c = 0; c < cols; c++) {
      int val = grid[r][c];
      if (val == 0) return false;
      if (seen.contains(val)) return false;
      seen.add(val);
    }
    return true;
  }

  bool _isColFullAndValid(int c) {
    Set<int> seen = {};
    for (int r = 0; r < rows; r++) {
      int val = grid[r][c];
      if (val == 0) return false;
      if (seen.contains(val)) return false;
      seen.add(val);
    }
    return true;
  }

  bool _isBlockFullAndValid(int br, int bc) {
    Set<int> seen = {};
    for (int i = 0; i < 2; i++) {
      for (int j = 0; j < 3; j++) {
        int val = grid[br + i][bc + j];
        if (val == 0) return false;
        if (seen.contains(val)) return false;
        seen.add(val);
      }
    }
    return true;
  }

  @override
  void dispose() {}
}
