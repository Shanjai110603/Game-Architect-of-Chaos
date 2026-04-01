import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

class SweetPopupComponent extends TextComponent {
  SweetPopupComponent({required String text, required Vector2 position})
    : super(
        text: text,
        position: position,
        anchor: Anchor.center,
        textRenderer: TextPaint(
          style: const TextStyle(
            fontSize: 36,
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            shadows: [
              Shadow(
                color: Colors.pinkAccent,
                blurRadius: 10,
                offset: Offset(2, 2),
              ),
              Shadow(
                color: Colors.deepPurple,
                blurRadius: 15,
                offset: Offset(-2, 2),
              ),
            ],
          ),
        ),
      );

  @override
  Future<void> onLoad() async {
    // 1. Pop in (Scale up)
    add(
      ScaleEffect.to(
        Vector2.all(1.5),
        EffectController(duration: 0.2, curve: Curves.easeOutBack),
      ),
    );

    // 2. Float up slightly
    add(
      MoveEffect.by(
        Vector2(0, -50),
        EffectController(duration: 1.0, curve: Curves.easeOut),
      ),
    );

    // 3. Fade out and die
    add(
      OpacityEffect.fadeOut(
        EffectController(duration: 0.5, startDelay: 0.5),
        onComplete: removeFromParent,
      ),
    );
  }
}
