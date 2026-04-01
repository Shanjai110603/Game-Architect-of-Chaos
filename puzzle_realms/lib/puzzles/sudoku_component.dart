import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'sudoku_engine.dart';

/// A single cell in the Sudoku grid
class SudokuCellComponent extends PositionComponent with TapCallbacks {
  final int row;
  final int col;
  final SudokuEngine engine;
  final VoidCallback onCellUpdated;

  late TextComponent _textComp;

  SudokuCellComponent({
    required this.row,
    required this.col,
    required this.engine,
    required this.onCellUpdated,
    required double size,
  }) : super(size: Vector2.all(size));

  @override
  Future<void> onLoad() async {
    _textComp = TextComponent(
      text: _getValueString(),
      textRenderer: TextPaint(style: _getTextStyle()),
    );
    // Center text
    _textComp.position = Vector2(size.x / 2, size.y / 2);
    _textComp.anchor = Anchor.center;
    add(_textComp);
  }

  String _getValueString() {
    int val = engine.grid[row][col];
    return val == 0 ? '' : val.toString();
  }

  TextStyle _getTextStyle() {
    bool isLocked = engine.locked[row][col];
    return TextStyle(
      fontSize: size.x * 0.5,
      fontWeight: isLocked ? FontWeight.w900 : FontWeight.bold,
      color: isLocked ? Colors.white : const Color(0xFFFFCC00),
      shadows: [if (isLocked) const Shadow(color: Colors.black, blurRadius: 4)],
    );
  }

  @override
  void render(Canvas canvas) {
    bool isLocked = engine.locked[row][col];

    // Background
    final bgPaint = Paint()..color = isLocked ? Colors.white12 : Colors.black45;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), bgPaint);

    // Borders
    final borderPaint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), borderPaint);

    // Thicker 2x3 block borders
    final thickPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    if (col % 3 == 0)
      canvas.drawLine(Offset(0, 0), Offset(0, size.y), thickPaint);
    if (col == engine.cols - 1)
      canvas.drawLine(Offset(size.x, 0), Offset(size.x, size.y), thickPaint);
    if (row % 2 == 0)
      canvas.drawLine(Offset(0, 0), Offset(size.x, 0), thickPaint);
    if (row == engine.rows - 1)
      canvas.drawLine(Offset(0, size.y), Offset(size.x, size.y), thickPaint);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (engine.locked[row][col]) return;

    // Cycle 0 -> 1 -> 2 -> 3 -> 4 -> 5 -> 6 -> 0
    int current = engine.grid[row][col];
    int next = (current + 1) % 7;

    engine.placeNumber(row, col, next);

    _textComp.text = _getValueString();
    onCellUpdated();
  }

  void refresh() {
    _textComp.text = _getValueString();
  }
}

class SudokuComponent extends PositionComponent {
  final SudokuEngine engine;
  final double cellSize;

  final Map<String, SudokuCellComponent> _cells = {};

  SudokuComponent({required this.engine, this.cellSize = 48.0}) {
    size = Vector2(engine.cols * cellSize, engine.rows * cellSize);
  }

  @override
  Future<void> onLoad() async {
    for (int r = 0; r < engine.rows; r++) {
      for (int c = 0; c < engine.cols; c++) {
        final cell = SudokuCellComponent(
          row: r,
          col: c,
          engine: engine,
          size: cellSize,
          onCellUpdated: _onAnyCellUpdated,
        )..position = Vector2(c * cellSize, r * cellSize);

        add(cell);
        _cells['${r}_$c'] = cell;
      }
    }
  }

  void _onAnyCellUpdated() {
    // When a match happens in the engine, it clears the grid values.
    // We must refresh all unlocked cells to reflect the clearing.
    for (int r = 0; r < engine.rows; r++) {
      for (int c = 0; c < engine.cols; c++) {
        if (!engine.locked[r][c]) {
          _cells['${r}_$c']?.refresh();
        }
      }
    }
  }
}
