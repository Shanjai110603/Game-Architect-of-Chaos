import 'dart:math';
import 'puzzle_engine.dart';

/// Represents a bubble in the grid
class Bubble {
  int colorId; // 0 = empty, 1-5 = colors
  bool isConnected = false;
  Bubble(this.colorId);
}

/// The logical engine for the bubble shooter.
/// Uses a staggered grid logic where odd rows are shifted by half a column.
class BubbleEngine implements PuzzleEngine {
  final int rows;
  final int cols;

  late List<List<Bubble>> grid;
  final Random _random = Random();
  Function(int)? onMatch;

  int currentShooterColor = 1;
  int nextShooterColor = 2;

  BubbleEngine({this.rows = 11, this.cols = 8, this.onMatch}) {
    initialize();
  }

  @override
  void initialize() {
    grid = List.generate(rows, (r) {
      return List.generate(cols, (c) {
        // Fill top 4 rows with bubbles
        if (r < 4) {
          return Bubble(_random.nextInt(5) + 1);
        }
        return Bubble(0);
      });
    });
    _reloadShooter();
  }

  void _reloadShooter() {
    currentShooterColor = nextShooterColor;
    nextShooterColor = _random.nextInt(5) + 1;
  }

  /// Fire a bubble from the bottom center to the given coordinate target.
  /// (Simplified aiming: calculates the first collision raycast style)
  /// Returns the grid coordinates (row, col) where it landed, or null if it flew off.
  List<int>? fireBubble(double dx, double dy) {
    if (dx == 0 && dy == 0) return null;

    // Normalize direction vector
    double len = sqrt(dx * dx + dy * dy);
    double dirX = dx / len;
    double dirY = dy / len;

    // A simple raycast simulating a radius-1 bubble against grid coordinates
    double cx = cols / 2; // Start from bottom center (x)
    double cy = rows.toDouble() - 0.5; // Start from bottom center (y)

    // We walk the ray until we hit an occupied cell or top wall
    int hitR = -1;
    int hitC = -1;

    double step = 0.2;
    while (cy >= 0) {
      cx += dirX * step;
      cy += dirY * step;

      // Bounce on left/right walls
      if (cx < 0) {
        cx = -cx;
        dirX = -dirX;
      } else if (cx >= cols - 0.5) {
        cx = (cols - 0.5) - (cx - (cols - 0.5));
        dirX = -dirX;
      }

      int r = cy.round();
      // Calculate column considering staggered odd rows
      double effectiveCx = r % 2 != 0 ? cx - 0.5 : cx;
      int c = effectiveCx.round();

      if (r < 0) {
        // Hit ceiling
        hitR = 0;
        hitC = c.clamp(0, cols - 1);
        break;
      }

      if (c >= 0 && c < cols && r < rows) {
        if (grid[r][c].colorId != 0) {
          // Hit an existing bubble, snap to the PREVIOUS empty position (approximate)
          cy -= dirY * step;
          cx -= dirX * step;

          hitR = cy.round();
          double prevCx = hitR % 2 != 0 ? cx - 0.5 : cx;
          hitC = prevCx.round().clamp(0, cols - 1);

          if (hitR >= rows) hitR = rows - 1; // Bound check bottom
          break;
        }
      }
    }

    if (hitR != -1 && hitC != -1) {
      // Place it
      grid[hitR][hitC] = Bubble(currentShooterColor);
      _reloadShooter();

      // Check for matches starting from the landed bubble
      int matches = _findAndClearMatches(hitR, hitC);

      // Only check disconnections if we cleared something
      if (matches >= 3) {
        _dropDisconnectedBubbles();
        if (onMatch != null) {
          onMatch!(matches);
        }
      }
      return [hitR, hitC];
    }

    _reloadShooter(); // Missed the board, just reload
    return null;
  }

  int _findAndClearMatches(int startR, int startC) {
    int targetColor = grid[startR][startC].colorId;
    if (targetColor == 0) return 0;

    List<List<int>> cluster = [];
    List<List<int>> q = [
      [startR, startC],
    ];
    Set<String> visited = {'${startR}_$startC'};

    while (q.isNotEmpty) {
      var curr = q.removeAt(0);
      cluster.add(curr);

      for (var n in _getNeighbors(curr[0], curr[1])) {
        if (grid[n[0]][n[1]].colorId == targetColor &&
            !visited.contains('${n[0]}_${n[1]}')) {
          visited.add('${n[0]}_${n[1]}');
          q.add(n);
        }
      }
    }

    if (cluster.length >= 3) {
      for (var c in cluster) {
        grid[c[0]][c[1]].colorId = 0;
      }
      return cluster.length;
    }
    return 0; // Not enough for a match
  }

  void _dropDisconnectedBubbles() {
    // 1. Mark all connected to ceiling (row 0)
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        grid[r][c].isConnected = false;
      }
    }

    List<List<int>> q = [];
    for (int c = 0; c < cols; c++) {
      if (grid[0][c].colorId != 0) {
        grid[0][c].isConnected = true;
        q.add([0, c]);
      }
    }

    while (q.isNotEmpty) {
      var curr = q.removeAt(0);
      for (var n in _getNeighbors(curr[0], curr[1])) {
        if (grid[n[0]][n[1]].colorId != 0 && !grid[n[0]][n[1]].isConnected) {
          grid[n[0]][n[1]].isConnected = true;
          q.add(n);
        }
      }
    }

    // 2. Clear those not connected
    int dropped = 0;
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c].colorId != 0 && !grid[r][c].isConnected) {
          grid[r][c].colorId = 0; // Drop it
          dropped++;
        }
      }
    }

    if (dropped > 0 && onMatch != null) {
      // Score bonus for causing drops
      onMatch!(dropped * 2);
    }
  }

  List<List<int>> _getNeighbors(int r, int c) {
    List<List<int>> neighbors = [];
    // Even rows vs Odd rows staggered math
    bool isOdd = r % 2 != 0;

    List<List<int>> offsets;
    if (isOdd) {
      offsets = [
        [-1, 0],
        [-1, 1],
        [0, -1],
        [0, 1],
        [1, 0],
        [1, 1],
      ];
    } else {
      offsets = [
        [-1, -1],
        [-1, 0],
        [0, -1],
        [0, 1],
        [1, -1],
        [1, 0],
      ];
    }

    for (var o in offsets) {
      int nr = r + o[0];
      int nc = c + o[1];
      if (nr >= 0 && nr < rows && nc >= 0 && nc < cols) {
        neighbors.add([nr, nc]);
      }
    }
    return neighbors;
  }

  @override
  void checkMatches() {
    // Usually triggered lazily in match3, here it is eager via fireBubble
  }

  @override
  void dispose() {}
}
