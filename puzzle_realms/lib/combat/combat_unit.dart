import 'package:flutter/material.dart';

/// GDD §13 — Full hero roster with defense, speed, luck, XP
enum UnitType {
  // Player heroes
  knight,
  archer,
  mage,
  tank,
  paladin,
  assassin,
  alchemist,
  // Enemies — World 1
  slime,
  goblinScavenger,
  stoneBeast,
  // Enemies — World 2
  crystalWolf,
  gemSpirit,
  energyConstruct,
  // Enemies — World 3
  seaSpirit,
  corruptedFish,
  stormCreature,
  // Bosses
  stoneGuardian,
  gemQueen,
  leviathan,
  numberOracle,
  chaosArchitect,
  // Generic
  goblin,
  orc,
  wizard,
  dragon,
}

enum UnitTeam { player, enemy }

/// GDD §13 hero stat profile
class HeroProfile {
  final int baseHp;
  final int baseAttack;
  final int baseDefense;
  final int baseSpeed;
  final int baseLuck;

  const HeroProfile({
    required this.baseHp,
    required this.baseAttack,
    required this.baseDefense,
    required this.baseSpeed,
    required this.baseLuck,
  });
}

const Map<UnitType, HeroProfile> heroProfiles = {
  UnitType.knight: HeroProfile(
    baseHp: 100,
    baseAttack: 15,
    baseDefense: 10,
    baseSpeed: 5,
    baseLuck: 3,
  ),
  UnitType.archer: HeroProfile(
    baseHp: 80,
    baseAttack: 12,
    baseDefense: 5,
    baseSpeed: 8,
    baseLuck: 5,
  ),
  UnitType.mage: HeroProfile(
    baseHp: 60,
    baseAttack: 25,
    baseDefense: 3,
    baseSpeed: 6,
    baseLuck: 7,
  ),
  UnitType.tank: HeroProfile(
    baseHp: 150,
    baseAttack: 8,
    baseDefense: 20,
    baseSpeed: 2,
    baseLuck: 2,
  ),
  UnitType.paladin: HeroProfile(
    baseHp: 110,
    baseAttack: 10,
    baseDefense: 15,
    baseSpeed: 4,
    baseLuck: 8,
  ),
  UnitType.assassin: HeroProfile(
    baseHp: 70,
    baseAttack: 20,
    baseDefense: 4,
    baseSpeed: 10,
    baseLuck: 6,
  ),
  UnitType.alchemist: HeroProfile(
    baseHp: 75,
    baseAttack: 14,
    baseDefense: 6,
    baseSpeed: 7,
    baseLuck: 9,
  ),
  // Enemies — World 1
  UnitType.slime: HeroProfile(
    baseHp: 40,
    baseAttack: 4,
    baseDefense: 0,
    baseSpeed: 3,
    baseLuck: 1,
  ),
  UnitType.goblinScavenger: HeroProfile(
    baseHp: 60,
    baseAttack: 7,
    baseDefense: 2,
    baseSpeed: 5,
    baseLuck: 2,
  ),
  UnitType.stoneBeast: HeroProfile(
    baseHp: 120,
    baseAttack: 12,
    baseDefense: 8,
    baseSpeed: 2,
    baseLuck: 1,
  ),
  // Generic
  UnitType.goblin: HeroProfile(
    baseHp: 50,
    baseAttack: 6,
    baseDefense: 2,
    baseSpeed: 4,
    baseLuck: 2,
  ),
  UnitType.orc: HeroProfile(
    baseHp: 90,
    baseAttack: 10,
    baseDefense: 5,
    baseSpeed: 3,
    baseLuck: 1,
  ),
};

class CombatUnit {
  String name;
  UnitType type;
  UnitTeam team;

  // Core combat stats
  int hp;
  int maxHp;
  int attack;
  int defense;
  int speed;
  int luck;

  // RPG progression
  int level;
  int xp;

  int row;
  int col;

  CombatUnit({
    required this.name,
    required this.type,
    required this.team,
    required this.maxHp,
    required this.attack,
    required this.row,
    required this.col,
    this.defense = 0,
    this.speed = 4,
    this.luck = 3,
    this.level = 1,
  }) : hp = maxHp,
       xp = 0;

  /// Factory: create from GDD profile
  factory CombatUnit.fromProfile({
    required String name,
    required UnitType type,
    required UnitTeam team,
    required int row,
    required int col,
    int level = 1,
  }) {
    final p =
        heroProfiles[type] ??
        const HeroProfile(
          baseHp: 50,
          baseAttack: 8,
          baseDefense: 2,
          baseSpeed: 4,
          baseLuck: 3,
        );
    final boost = (level - 1) * 0.08; // 8% stat gain per level
    return CombatUnit(
      name: name,
      type: type,
      team: team,
      maxHp: (p.baseHp * (1 + boost)).round(),
      attack: (p.baseAttack * (1 + boost)).round(),
      defense: (p.baseDefense * (1 + boost)).round(),
      speed: p.baseSpeed,
      luck: p.baseLuck,
      row: row,
      col: col,
      level: level,
    );
  }

  /// Add XP and level-up if threshold reached
  bool addXp(int amount) {
    xp += amount;
    final threshold = level * 100;
    if (xp >= threshold) {
      xp -= threshold;
      level++;
      maxHp = (maxHp * 1.08).round();
      hp = (hp * 1.08).round();
      attack = (attack * 1.08).round();
      defense = (defense * 1.08).round();
      return true; // leveled up
    }
    return false;
  }

  /// Compute actual damage received accounting for defense
  int receiveDamage(int rawDamage) {
    final actual = (rawDamage - defense).clamp(1, 9999);
    hp -= actual;
    return actual;
  }

  bool get isAlive => hp > 0;
  double get hpPercent => hp / maxHp;

  List<Offset> getValidMoves(int gridRows, int gridCols) {
    List<Offset> moves = [];
    switch (type) {
      case UnitType.knight:
        // GDD: L-shaped (chess knight)
        for (final o in [
          const Offset(-2, -1),
          const Offset(-2, 1),
          const Offset(-1, -2),
          const Offset(-1, 2),
          const Offset(1, -2),
          const Offset(1, 2),
          const Offset(2, -1),
          const Offset(2, 1),
        ]) {
          final nr = row + o.dx.toInt();
          final nc = col + o.dy.toInt();
          if (nr >= 0 && nr < gridRows && nc >= 0 && nc < gridCols) {
            moves.add(Offset(nr.toDouble(), nc.toDouble()));
          }
        }
        break;
      case UnitType.archer:
        // GDD: diagonal (up to 3 cells)
        for (final d in [
          const Offset(-1, -1),
          const Offset(-1, 1),
          const Offset(1, -1),
          const Offset(1, 1),
        ]) {
          for (int step = 1; step <= 3; step++) {
            final nr = row + (d.dx * step).toInt();
            final nc = col + (d.dy * step).toInt();
            if (nr >= 0 && nr < gridRows && nc >= 0 && nc < gridCols) {
              moves.add(Offset(nr.toDouble(), nc.toDouble()));
            }
          }
        }
        break;
      case UnitType.mage:
        // GDD: teleport 1-3 cells any direction
        for (int dr = -3; dr <= 3; dr++) {
          for (int dc = -3; dc <= 3; dc++) {
            if (dr == 0 && dc == 0) continue;
            if (dr.abs() > 3 || dc.abs() > 3) continue;
            final nr = row + dr;
            final nc = col + dc;
            if (nr >= 0 && nr < gridRows && nc >= 0 && nc < gridCols) {
              moves.add(Offset(nr.toDouble(), nc.toDouble()));
            }
          }
        }
        break;
      case UnitType.assassin:
        // GDD: any direction, up to 2 cells
        for (int dr = -2; dr <= 2; dr++) {
          for (int dc = -2; dc <= 2; dc++) {
            if (dr == 0 && dc == 0) continue;
            final nr = row + dr;
            final nc = col + dc;
            if (nr >= 0 && nr < gridRows && nc >= 0 && nc < gridCols) {
              moves.add(Offset(nr.toDouble(), nc.toDouble()));
            }
          }
        }
        break;
      default:
        // GDD: 1 step orthogonal
        for (final o in [
          const Offset(0, 1),
          const Offset(0, -1),
          const Offset(1, 0),
          const Offset(-1, 0),
        ]) {
          final nr = row + o.dx.toInt();
          final nc = col + o.dy.toInt();
          if (nr >= 0 && nr < gridRows && nc >= 0 && nc < gridCols) {
            moves.add(Offset(nr.toDouble(), nc.toDouble()));
          }
        }
    }
    return moves;
  }
}
