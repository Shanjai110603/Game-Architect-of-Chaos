import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'combat_unit.dart';

/// Spawns Puzzle & Dragons-style particle burst on tile match.
/// Uses Flame ParticleSystemComponent with AcceleratedParticle.
class MatchParticleEmitter {
  static final _rng = Random();

  /// Call this from PuzzleRealmsGame after a match is made.
  /// [position] is the screen position of the cleared tile.
  /// [color] is the tile color.
  static ParticleSystemComponent burst({
    required Vector2 position,
    required Color color,
    int count = 12,
  }) {
    return ParticleSystemComponent(
      position: position,
      particle: Particle.generate(
        count: count,
        generator: (i) {
          final angle = (i / count) * 2 * pi;
          final speed = 60.0 + _rng.nextDouble() * 80;
          final vx = cos(angle) * speed;
          final vy = sin(angle) * speed;
          final size = 4.0 + _rng.nextDouble() * 4;

          return AcceleratedParticle(
            lifespan: 0.6 + _rng.nextDouble() * 0.4,
            speed: Vector2(vx, vy),
            acceleration: Vector2(0, 120), // gravity pull
            child: CircleParticle(
              radius: size,
              paint: Paint()..color = color.withValues(alpha: 0.85),
            ),
          );
        },
      ),
    );
  }

  /// Larger burst for combo x3+
  static ParticleSystemComponent comboBurst({
    required Vector2 position,
    required int comboLevel,
  }) {
    final colors = [
      Colors.yellow,
      Colors.orange,
      Colors.deepOrange,
      Colors.purple,
    ];
    final color = colors[(comboLevel - 1).clamp(0, colors.length - 1)];

    return ParticleSystemComponent(
      position: position,
      particle: Particle.generate(
        count: 20 + comboLevel * 5,
        generator: (i) {
          final angle = _rng.nextDouble() * 2 * pi;
          final speed = 80.0 + _rng.nextDouble() * 140;
          final lifespan = 0.7 + _rng.nextDouble() * 0.5;

          return AcceleratedParticle(
            lifespan: lifespan,
            speed: Vector2(cos(angle) * speed, sin(angle) * speed),
            acceleration: Vector2(0, 100),
            child: ComposedParticle(
              lifespan: lifespan,
              children: [
                ScalingParticle(
                  lifespan: lifespan,
                  to: 0,
                  child: CircleParticle(
                    radius: 5.0 + comboLevel.toDouble(),
                    paint: Paint()..color = color,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// RPG Spell Juice (Bricks Breaker Style)
  /// Spawns distinct attack spells directly on the enemy/player hit.
  static ParticleSystemComponent combatHit({
    required Vector2 position,
    required UnitType attackerType,
  }) {
    Color particleColor = Colors.white;
    int particleCount = 15;
    double blastSpeed = 100.0;

    switch (attackerType) {
      case UnitType.mage:
        particleColor = Colors.purpleAccent; // Arcane Lightning
        particleCount = 30;
        blastSpeed = 200.0;
        break;
      case UnitType.archer:
        particleColor = Colors.yellow; // Piercing Arrow
        particleCount = 10;
        blastSpeed = 300.0;
        break;
      case UnitType.knight:
        particleColor = Colors.grey.shade300; // Steel Slash
        particleCount = 20;
        break;
      case UnitType.alchemist:
      case UnitType.slime:
        particleColor = Colors.greenAccent; // Poison Splash
        particleCount = 25;
        blastSpeed = 80.0;
        break;
      case UnitType.goblin:
      case UnitType.goblinScavenger:
        particleColor = Colors.deepOrange; // Dirty hit
        break;
      default:
        particleColor = Colors.redAccent;
    }

    return ParticleSystemComponent(
      position: position,
      particle: Particle.generate(
        count: particleCount,
        generator: (i) {
          final angle = _rng.nextDouble() * 2 * pi;
          final speed = blastSpeed * 0.5 + _rng.nextDouble() * blastSpeed;
          final lifespan = 0.3 + _rng.nextDouble() * 0.4;

          return AcceleratedParticle(
            lifespan: lifespan,
            speed: Vector2(cos(angle) * speed, sin(angle) * speed),
            acceleration: attackerType == UnitType.slime
                ? Vector2(0, 150)
                : Vector2.zero(),
            child: ScalingParticle(
              lifespan: lifespan,
              to: 0,
              child: CircleParticle(
                radius: attackerType == UnitType.mage ? 2.0 : 4.0,
                paint: Paint()..color = particleColor,
              ),
            ),
          );
        },
      ),
    );
  }
}
