import 'puzzle_engine.dart';
import 'dart:math';

/// A simplified Tetris/Wood-block style puzzle engine.
/// The player places polyomino shapes onto a grid, and if a row or column fills, it clears.
class BlockPuzzleEngine implements PuzzleEngine {
  final int rows;
  final int cols;

  late List<List<int>> grid;
  final Random _random = Random();
  Function(int)? onMatch;

  // Track the current shapes the player can place
  late List<List<List<int>>> currentShapes;

  BlockPuzzleEngine({this.rows = 8, this.cols = 8, this.onMatch}) {
    initialize();
  }

  @override
  void initialize() {
    grid = List.generate(rows, (_) => List.filled(cols, 0));
    _generateShapes();
  }

  void _generateShapes() {
    currentShapes = [_getRandomShape(), _getRandomShape(), _getRandomShape()];
  }

  List<List<int>> _getRandomShape() {
    final shapes = [
      // 1x1 dot
      [
        [1],
      ],
      // 2x2 square
      [
        [1, 1],
        [1, 1],
      ],
      // 3x1 line
      [
        [1, 1, 1],
      ],
      // 1x3 line
      [
        [1],
        [1],
        [1],
      ],
      // L shape
      [
        [1, 0],
        [1, 0],
        [1, 1],
      ],
      // Reverse L
      [
        [0, 1],
        [0, 1],
        [1, 1],
      ],
    ];
    return shapes[_random.nextInt(shapes.length)];
  }

  /// Attempts to place a shape at the given top-left grid coordinates.
  /// [shapeIndex] is 0, 1, or 2 referring to the currently available shapes.
  /// Returns true if successful.
  bool placeShape(int shapeIndex, int targetRow, int targetCol) {
    if (shapeIndex < 0 || shapeIndex >= currentShapes.length) return false;
    final shape = currentShapes[shapeIndex];
    if (shape.isEmpty) return false;

    // Check bounds and overlap
    for (int r = 0; r < shape.length; r++) {
      for (int c = 0; c < shape[r].length; c++) {
        if (shape[r][c] != 0) {
          int gr = targetRow + r;
          int gc = targetCol + c;
          if (gr < 0 || gr >= rows || gc < 0 || gc >= cols)
            return false; // Out of bounds
          if (grid[gr][gc] != 0) return false; // Overlap
        }
      }
    }

    // Place
    int pieceColorMultiplier = _random.nextInt(4) + 1; // Assign a random color
    for (int r = 0; r < shape.length; r++) {
      for (int c = 0; c < shape[r].length; c++) {
        if (shape[r][c] != 0) {
          int gr = targetRow + r;
          int gc = targetCol + c;
          grid[gr][gc] = pieceColorMultiplier;
        }
      }
    }

    // Remove used shape
    currentShapes[shapeIndex] = [];

    // If all shapes used, generate 3 new ones
    if (currentShapes.every((s) => s.isEmpty)) {
      _generateShapes();
    }

    checkMatches();
    return true;
  }

  @override
  void checkMatches() {
    int totalCleared = 0;
    List<int> fullRows = [];
    List<int> fullCols = [];

    // Find full rows
    for (int r = 0; r < rows; r++) {
      bool isFull = true;
      for (int c = 0; c < cols; c++) {
        if (grid[r][c] == 0) {
          isFull = false;
          break;
        }
      }
      if (isFull) fullRows.add(r);
    }

    // Find full cols
    for (int c = 0; c < cols; c++) {
      bool isFull = true;
      for (int r = 0; r < rows; r++) {
        if (grid[r][c] == 0) {
          isFull = false;
          break;
        }
      }
      if (isFull) fullCols.add(c);
    }

    // Clear rows
    for (int r in fullRows) {
      for (int c = 0; c < cols; c++) {
        grid[r][c] = 0;
      }
      totalCleared += cols;
    }

    // Clear cols
    for (int c in fullCols) {
      for (int r = 0; r < rows; r++) {
        // Only count if not already cleared by a row clear
        if (grid[r][c] != 0 || !fullRows.contains(r)) {
          grid[r][c] = 0;
          if (!fullRows.contains(r)) totalCleared++;
        }
      }
    }

    if (totalCleared > 0 && onMatch != null) {
      // In Tetris-style, clearing 1 line (8 blocks) is basic. Multi-lines are massive combos.
      int linesCleared = fullRows.length + fullCols.length;
      onMatch!(linesCleared * 5); // 5 energy per line cleared
    }
  }

  @override
  void dispose() {}
}
