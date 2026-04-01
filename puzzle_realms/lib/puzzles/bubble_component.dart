import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flame/effects.dart';
import 'bubble_engine.dart';

/// Renders a single bubble on the hex grid
class BubbleSpriteComponent extends CircleComponent {
  final int colorId;

  BubbleSpriteComponent({required this.colorId, required double radius})
    : super(radius: radius, anchor: Anchor.center) {
    paint.color = _getColor(colorId);

    // Add a slight gradient/highlight for a 3D bubble look
    add(
      CircleComponent(
        radius: radius * 0.3,
        position: Vector2(radius * 0.4, radius * 0.4),
        paint: Paint()..color = Colors.white.withOpacity(0.4),
      ),
    );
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
        return Colors.transparent;
    }
  }
}

class BubbleComponent extends PositionComponent with TapCallbacks {
  final BubbleEngine engine;
  final double cellSize;

  final Map<String, BubbleSpriteComponent> _bubbles = {};
  BubbleSpriteComponent? _shooterBubble;
  BubbleSpriteComponent? _nextShooterBubble;

  bool _isShooting = false;

  BubbleComponent({required this.engine, this.cellSize = 32.0}) {
    // Determine bounds based on staggered rows
    size = Vector2(
      engine.cols * cellSize + (cellSize / 2),
      engine.rows * cellSize,
    );
  }

  @override
  Future<void> onLoad() async {
    _syncGrid();
    _spawnShooter();
  }

  void _syncGrid() {
    for (var b in _bubbles.values) {
      b.removeFromParent();
    }
    _bubbles.clear();

    double radius = cellSize / 2 * 0.9; // Slight padding

    for (int r = 0; r < engine.rows; r++) {
      for (int c = 0; c < engine.cols; c++) {
        int color = engine.grid[r][c].colorId;
        if (color != 0) {
          final b = BubbleSpriteComponent(colorId: color, radius: radius);
          b.position = _getGridPosition(r, c);
          add(b);
          _bubbles['${r}_$c'] = b;
        }
      }
    }
  }

  Vector2 _getGridPosition(int r, int c) {
    bool isOdd = r % 2 != 0;
    double x = c * cellSize + (cellSize / 2);
    if (isOdd) x += cellSize / 2;
    // Y is slightly compressed for hex packing
    double y = r * cellSize * 0.866 + (cellSize / 2);
    return Vector2(x, y);
  }

  void _spawnShooter() {
    _shooterBubble?.removeFromParent();
    _nextShooterBubble?.removeFromParent();

    double radius = cellSize / 2 * 0.9;

    _shooterBubble = BubbleSpriteComponent(
      colorId: engine.currentShooterColor,
      radius: radius,
    );
    // Center bottom
    _shooterBubble!.position = Vector2(size.x / 2, size.y);
    add(_shooterBubble!);

    _nextShooterBubble = BubbleSpriteComponent(
      colorId: engine.nextShooterColor,
      radius: radius * 0.7,
    );
    // Bottom left slightly
    _nextShooterBubble!.position = Vector2(size.x / 2 - cellSize * 1.5, size.y);
    add(_nextShooterBubble!);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_isShooting) return;

    final touchPos = event.localPosition;
    final shooterPos = _shooterBubble!.position;

    final dx = touchPos.x - shooterPos.x;
    final dy = touchPos.y - shooterPos.y;

    // Must shoot upwards
    if (dy >= 0) return;

    _isShooting = true;

    // Determine landing spot logic via engine raycast
    var hit = engine.fireBubble(dx, dy);

    if (hit != null) {
      int hitR = hit[0];
      int hitC = hit[1];

      // Animate the physical shot over time
      Vector2 targetPos = _getGridPosition(hitR, hitC);

      _shooterBubble!.add(
        MoveEffect.to(
          targetPos,
          EffectController(duration: 0.15, curve: Curves.easeOut),
          onComplete: () {
            _isShooting = false;
            _syncGrid();
            _spawnShooter();
          },
        ),
      );
    } else {
      // Shot bounced off the top without settling, just reset
      _isShooting = false;
      _syncGrid();
      _spawnShooter();
    }
  }
}
