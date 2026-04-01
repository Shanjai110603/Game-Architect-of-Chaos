import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class DamageTextComponent extends TextComponent {
  double lifeTimer = 0.0;
  final double lifespan = 1.0;

  DamageTextComponent({required String text, required Vector2 position})
    : super(
        text: text,
        position: position,
        textRenderer: TextPaint(
          style: const TextStyle(
            fontSize: 22,
            color: Colors.redAccent,
            fontWeight: FontWeight.bold,
            shadows: [Shadow(color: Colors.black, blurRadius: 4)],
          ),
        ),
      );

  @override
  void update(double dt) {
    super.update(dt);
    lifeTimer += dt;
    position.y -= dt * 40; // Slowly float up
    if (lifeTimer >= lifespan) {
      removeFromParent();
    }
  }
}
