import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

/// Represents a single animatable gem on the board.
class GemComponent extends PositionComponent {
  int type;
  int gridRow;
  int gridCol;
  final double sizeInPixels;

  late TextComponent _emojiComponent;

  GemComponent({
    required this.type,
    required this.gridRow,
    required this.gridCol,
    required this.sizeInPixels,
  }) : super(size: Vector2.all(sizeInPixels));

  @override
  Future<void> onLoad() async {
    _emojiComponent = TextComponent(
      text: _getEmojiForType(type),
      textRenderer: TextPaint(style: TextStyle(fontSize: sizeInPixels * 0.65)),
    );
    // Center emoji in cell
    _emojiComponent.position = Vector2(
      (sizeInPixels - _emojiComponent.size.x) / 2,
      (sizeInPixels - _emojiComponent.size.y) / 2,
    );
    add(_emojiComponent);
  }

  void updateType(int newType) {
    type = newType;
    _emojiComponent.text = _getEmojiForType(type);

    // Pulse animation for special tiles
    if (type >= 100) {
      add(
        ScaleEffect.by(
          Vector2.all(1.2),
          EffectController(duration: 0.4, reverseDuration: 0.4, infinite: true),
        ),
      );
    }
  }

  String _getEmojiForType(int type) {
    switch (type) {
      case 1:
        return "🔴";
      case 2:
        return "🔵";
      case 3:
        return "🟢";
      case 4:
        return "🟡";
      case 5:
        return "🟣";
      case 100:
        return "💣"; // Bomb
      case 101:
        return "🚀"; // Rocket
      case 102:
        return "⚡"; // Lightning
      case 103:
        return "🌈"; // Rainbow
      default:
        return "⚪";
    }
  }

  /// Triggers a visual swap to a new cell coordinate
  void moveToGrid(int newRow, int newCol) {
    gridRow = newRow;
    gridCol = newCol;
    final Vector2 targetPos = Vector2(
      newCol * sizeInPixels,
      newRow * sizeInPixels,
    );

    // Remove existing move effects so they don't fight
    children.whereType<MoveEffect>().forEach((e) => e.removeFromParent());

    add(
      MoveEffect.to(
        targetPos,
        EffectController(duration: 0.25, curve: Curves.easeInOut),
      ),
    );
  }

  /// Drop from top animation
  void dropIn(int targetRow, int targetCol, double delay) {
    gridRow = targetRow;
    gridCol = targetCol;
    final targetPos = Vector2(
      targetCol * sizeInPixels,
      targetRow * sizeInPixels,
    );

    // Start way above
    position = Vector2(targetPos.x, -sizeInPixels * 2);

    add(
      MoveEffect.to(
        targetPos,
        EffectController(
          duration: 0.4,
          curve: Curves.bounceOut,
          startDelay: delay,
        ),
      ),
    );
  }

  /// Shrink and disappear
  void implode(VoidCallback onComplete) {
    add(
      ScaleEffect.to(
        Vector2.zero(),
        EffectController(duration: 0.15, curve: Curves.easeIn),
        onComplete: onComplete,
      ),
    );
  }
}
