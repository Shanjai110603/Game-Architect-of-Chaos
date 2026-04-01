import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'block_puzzle_engine.dart';

/// A single square within a block shape, used for drawing colors
class BlockSquareComponent extends PositionComponent {
  final int colorId;
  BlockSquareComponent({required this.colorId, required double size})
    : super(size: Vector2.all(size));

  @override
  void render(Canvas canvas) {
    Color c = _getColor(colorId);
    final paint = Paint()..color = c;
    final r = Rect.fromLTWH(0, 0, size.x, size.y);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(4)),
      paint,
    );

    // Highlight
    final hlWait = Paint()..color = Colors.white24;
    canvas.drawLine(const Offset(2, 2), Offset(size.x - 2, 2), hlWait);
    canvas.drawLine(const Offset(2, 2), Offset(2, size.y - 2), hlWait);
  }

  Color _getColor(int id) {
    switch (id) {
      case 1:
        return Colors.blue;
      case 2:
        return Colors.red;
      case 3:
        return Colors.green;
      case 4:
        return Colors.orange;
      case 5:
        return Colors.purple;
      default:
        return Colors.grey.shade800;
    }
  }
}

/// A draggable shape consisting of multiple squares
class DraggableShapeComponent extends PositionComponent with DragCallbacks {
  final List<List<int>> shapeMatrix;
  final double cellSize;
  final int shapeIndex;
  final void Function(int index, Vector2 dropPosition)? onDrop;

  late Vector2 _startPosition;
  bool isDragging = false;

  DraggableShapeComponent({
    required this.shapeMatrix,
    required this.cellSize,
    required this.shapeIndex,
    this.onDrop,
  }) {
    int maxR = shapeMatrix.length;
    int maxC = shapeMatrix.isEmpty ? 0 : shapeMatrix[0].length;
    size = Vector2(maxC * cellSize, maxR * cellSize);
  }

  @override
  Future<void> onLoad() async {
    _startPosition = position.clone();

    // The random color multiplier for UI consistency before dropping
    int uiColor = shapeIndex + 1;

    for (int r = 0; r < shapeMatrix.length; r++) {
      for (int c = 0; c < shapeMatrix[r].length; c++) {
        if (shapeMatrix[r][c] != 0) {
          add(
            BlockSquareComponent(colorId: uiColor, size: cellSize)
              ..position = Vector2(c * cellSize, r * cellSize),
          );
        }
      }
    }
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    isDragging = true;
    priority = 100; // Bring to front
    // Scale up slightly to indicate dragging
    scale = Vector2.all(1.2);
    // Offset so finger doesn't block view
    position.y -= cellSize * 2;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    position += event.localDelta;
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    isDragging = false;
    priority = 0;
    scale = Vector2.all(1.0);

    // Calculate global center of the shape for drop detection
    final globalDropCenter = absolutePosition + (size / 2);

    if (onDrop != null) {
      onDrop!(shapeIndex, globalDropCenter);
    }
  }

  /// Called if placement failed, returns smoothly to origin dock
  void returnToDock() {
    position = _startPosition.clone();
  }
}

class BlockPuzzleComponent extends PositionComponent {
  final BlockPuzzleEngine engine;
  final double cellSize;

  final Map<String, BlockSquareComponent> _gridSquares = {};
  final List<DraggableShapeComponent> _shapeDocks = [];

  BlockPuzzleComponent({required this.engine, this.cellSize = 36.0}) {
    size = Vector2(engine.cols * cellSize, engine.rows * cellSize);
  }

  @override
  Future<void> onLoad() async {
    _syncGrid();
    _spawnShapes();
  }

  void _syncGrid() {
    // Remove all old
    for (var s in _gridSquares.values) {
      s.removeFromParent();
    }
    _gridSquares.clear();

    // Add new
    for (int r = 0; r < engine.rows; r++) {
      for (int c = 0; c < engine.cols; c++) {
        int colorId = engine.grid[r][c];
        if (colorId != 0) {
          final s = BlockSquareComponent(colorId: colorId, size: cellSize)
            ..position = Vector2(c * cellSize, r * cellSize);
          add(s);
          _gridSquares['${r}_$c'] = s;
        }
      }
    }
  }

  void _spawnShapes() {
    for (var s in _shapeDocks) {
      s.removeFromParent();
    }
    _shapeDocks.clear();

    final dockY = size.y + 40; // 40px below the grid
    final dockWidth = size.x / 3;

    for (int i = 0; i < engine.currentShapes.length; i++) {
      final matrix = engine.currentShapes[i];
      if (matrix.isEmpty) continue; // used

      double shapeCellSize = cellSize * 0.7; // Smaller in dock

      final shapeComp = DraggableShapeComponent(
        shapeMatrix: matrix,
        cellSize: shapeCellSize,
        shapeIndex: i,
        onDrop: _handleShapeDrop,
      );

      // Center in its 1/3rd section
      shapeComp.position = Vector2(
        (i * dockWidth) + (dockWidth / 2) - (shapeComp.size.x / 2),
        dockY,
      );

      add(shapeComp);
      _shapeDocks.add(shapeComp);
    }
  }

  void _handleShapeDrop(int shapeIndex, Vector2 globalDropCenter) {
    // Find closest grid cell to the drop center
    // Convert global to local grid coordinate
    final localPoint = absoluteToLocal(globalDropCenter);

    // We want the top-left of the shape to align with the grid.
    // The drop center is roughly the middle of the shape.
    final shapeMatrix = engine.currentShapes[shapeIndex];
    int shapeRows = shapeMatrix.length;
    int shapeCols = shapeMatrix[0].length;

    // Adjust from center drop coordinate to top-left grid coordinate
    double targetX = localPoint.x - ((shapeCols * cellSize) / 2);
    double targetY = localPoint.y - ((shapeRows * cellSize) / 2);

    int col = (targetX / cellSize).round();
    int row = (targetY / cellSize).round();

    bool success = engine.placeShape(shapeIndex, row, col);

    if (success) {
      _syncGrid();
      _spawnShapes();
    } else {
      // Find the specific shape component and snap it back
      final d = children.whereType<DraggableShapeComponent>().firstWhere(
        (c) => c.shapeIndex == shapeIndex,
      );
      d.returnToDock();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Draw empty grid
    final paintEmpty = Paint()
      ..color = Colors.white10
      ..style = PaintingStyle.fill;
    final paintStroke = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke;

    for (int r = 0; r < engine.rows; r++) {
      for (int c = 0; c < engine.cols; c++) {
        final rect = Rect.fromLTWH(
          c * cellSize,
          r * cellSize,
          cellSize,
          cellSize,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(4)),
          paintEmpty,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(4)),
          paintStroke,
        );
      }
    }
  }
}
