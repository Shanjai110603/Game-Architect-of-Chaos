import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'match3_engine.dart';
import 'gem_component.dart';

class Match3Component extends PositionComponent with TapCallbacks {
  final Match3Engine engine;
  final double cellSize;

  Vector2? _selectedCell;
  final Map<String, GemComponent> _gems = {};

  bool isAnimating = false;

  Match3Component({required this.engine, this.cellSize = 40.0}) {
    size = Vector2(engine.cols * cellSize, engine.rows * cellSize);
  }

  @override
  Future<void> onLoad() async {
    _syncGridToComponents(initialDrop: true);
  }

  String _gemKey(int r, int c) => '${r}_$c';

  /// Rebuilds the visual components to perfectly match the Engine's 2D array state.
  /// If [initialDrop] is true, triggers falling animations.
  void _syncGridToComponents({bool initialDrop = false}) {
    // 1. Remove gems that no longer exist in the logical grid
    final validKeys = <String>{};
    for (int r = 0; r < engine.rows; r++) {
      for (int c = 0; c < engine.cols; c++) {
        if (engine.grid[r][c] != 0) {
          validKeys.add(_gemKey(r, c));
        }
      }
    }

    final keysToRemove = _gems.keys
        .where((k) => !validKeys.contains(k))
        .toList();
    for (var k in keysToRemove) {
      final gem = _gems.remove(k);
      if (gem != null) {
        gem.implode(() => gem.removeFromParent());
      }
    }

    // 2. Add or update remaining gems
    for (int r = 0; r < engine.rows; r++) {
      for (int c = 0; c < engine.cols; c++) {
        int type = engine.grid[r][c];
        if (type == 0) continue;

        final key = _gemKey(r, c);
        if (_gems.containsKey(key)) {
          // Exists. Check if type changed
          if (_gems[key]!.type != type) {
            _gems[key]!.updateType(type);
          }
        } else {
          // New gem! Must drop in.
          final gem = GemComponent(
            type: type,
            gridRow: r,
            gridCol: c,
            sizeInPixels: cellSize,
          );
          _gems[key] = gem;
          add(gem);
          if (initialDrop) {
            gem.dropIn(r, c, (r * 0.05) + (c * 0.05));
          } else {
            // Drop from just above grid during gameplay
            gem.dropIn(r, c, 0.0);
          }
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Draw background grid lines
    final paintGrid = Paint()
      ..color = Colors.white12
      ..style = PaintingStyle.stroke;

    for (int r = 0; r <= engine.rows; r++) {
      canvas.drawLine(
        Offset(0, r * cellSize),
        Offset(engine.cols * cellSize, r * cellSize),
        paintGrid,
      );
    }
    for (int c = 0; c <= engine.cols; c++) {
      canvas.drawLine(
        Offset(c * cellSize, 0),
        Offset(c * cellSize, engine.rows * cellSize),
        paintGrid,
      );
    }

    // Draw selection highlight
    if (_selectedCell != null) {
      final selectPaint = Paint()
        ..color = const Color(0xFF9B7EF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawRect(
        Rect.fromLTWH(
          _selectedCell!.x * cellSize,
          _selectedCell!.y * cellSize,
          cellSize,
          cellSize,
        ),
        selectPaint,
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (isAnimating) return; // Block input during cascades

    final localPosition = event.localPosition;
    int col = (localPosition.x / cellSize).floor();
    int row = (localPosition.y / cellSize).floor();

    if (_selectedCell == null) {
      _selectedCell = Vector2(col.toDouble(), row.toDouble());
    } else {
      int r1 = _selectedCell!.y.toInt();
      int c1 = _selectedCell!.x.toInt();

      _performSwap(r1, c1, row, col);
      _selectedCell = null;
    }
  }

  Future<void> _performSwap(int r1, int c1, int r2, int c2) async {
    if ((r1 - r2).abs() + (c1 - c2).abs() != 1) return; // Adjacent only
    isAnimating = true;

    // Visual swap
    final gem1 = _gems[_gemKey(r1, c1)];
    final gem2 = _gems[_gemKey(r2, c2)];

    if (gem1 != null) gem1.moveToGrid(r2, c2);
    if (gem2 != null) gem2.moveToGrid(r1, c1);

    // Update map keys
    if (gem1 != null) _gems[_gemKey(r2, c2)] = gem1;
    if (gem2 != null) _gems[_gemKey(r1, c1)] = gem2;

    await Future.delayed(
      const Duration(milliseconds: 300),
    ); // wait for move animation

    // Logical swap
    bool swapSucceeded = engine.swap(r1, c1, r2, c2);

    if (!swapSucceeded) {
      // Revert swap visually
      if (gem1 != null) gem1.moveToGrid(r1, c1);
      if (gem2 != null) gem2.moveToGrid(r2, c2);
      if (gem1 != null) _gems[_gemKey(r1, c1)] = gem1;
      if (gem2 != null) _gems[_gemKey(r2, c2)] = gem2;
      await Future.delayed(const Duration(milliseconds: 300));
    } else {
      // If it was a special sweep, the engine already cleared tiles from the grid.
      // We must sync the UI once to trigger explosions for the swept tiles.
      if (!engine.hasMatches()) {
        _syncGridToComponents();
        await Future.delayed(const Duration(milliseconds: 250));
        engine.dropTiles();
        _syncGridToComponents();
        await Future.delayed(const Duration(milliseconds: 400));
      }
      await _processCascades();
    }
    isAnimating = false;
  }

  Future<void> _processCascades() async {
    // Candy Crush logic: Match -> Wait -> Drop -> Wait -> Loop
    while (engine.hasMatches()) {
      // Step 1: Let the engine calculate clears and spawn specials
      int cleared = engine.clearMatches();

      // Step 2: Sync UI (which implodes cleared gems and updates specials)
      _syncGridToComponents();

      // Fire callback (particles, combo score, combat attack)
      if (engine.onMatch != null && cleared > 0) {
        engine.onMatch!(cleared);
      }

      await Future.delayed(
        const Duration(milliseconds: 250),
      ); // let implode finish

      // Step 3: Engine drops gravity
      engine.dropTiles();

      // Step 4: Sync UI (Drops gems and spawns new ones from sky)
      _syncGridToComponents();
      await Future.delayed(
        const Duration(milliseconds: 400),
      ); // wait for drop bounce
    }
  }
}
