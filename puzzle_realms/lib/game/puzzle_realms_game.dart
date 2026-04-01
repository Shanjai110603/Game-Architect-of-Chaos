import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'dart:math' as math;
import '../combat/damage_text_component.dart';
import '../combat/match_particle_emitter.dart';
import '../puzzles/match3_engine.dart';
import '../puzzles/match3_component.dart';
import '../puzzles/block_puzzle_engine.dart';
import '../puzzles/block_puzzle_component.dart';
import '../puzzles/bubble_engine.dart';
import '../puzzles/bubble_component.dart';
import '../puzzles/sudoku_engine.dart';
import '../puzzles/sudoku_component.dart';
import '../puzzles/sweet_popup_component.dart';
import '../state/hero_roster_provider.dart';
import '../state/inventory_provider.dart';
import '../combat/combat_grid.dart';
import '../combat/combat_grid_component.dart';
import '../combat/combat_unit.dart';
import '../combat/combat_manager.dart';

/// Layout:
///  ┌──────────────────┐  <- top padding
///  │  ⚡ energy HUD   │
///  │                  │
///  │   MATCH-3 GRID   │  <- top half (puzzle)
///  │  (tap to match)  │
///  │                  │
///  ├──────────────────┤  <- divider
///  │  ⚔️ COMBAT GRID  │  <- bottom half
///  │  (move units)    │
///  └──────────────────┘
class PuzzleRealmsGame extends FlameGame {
  final VoidCallback? onStateChanged;
  final VoidCallback? onVictory;
  final String puzzleType; // 'Match3', 'Block', 'Bubble', or 'Sudoku'
  final HeroRosterProvider? heroRoster;
  final InventoryProvider? inventory;

  PuzzleRealmsGame({
    this.onStateChanged,
    this.onVictory,
    this.puzzleType = 'Match3',
    this.heroRoster,
    this.inventory,
  });

  // Puzzle (Dynamic)
  Match3Engine? match3Engine;
  Match3Component? match3Component;
  BlockPuzzleEngine? blockEngine;
  BlockPuzzleComponent? blockComponent;
  BubbleEngine? bubbleEngine;
  BubbleComponent? bubbleComponent;
  SudokuEngine? sudokuEngine;
  SudokuComponent? sudokuComponent;

  // Combat
  late CombatGrid combatGrid;
  late CombatManager combatManager;
  late CombatGridComponent combatComponent;
  bool combatManagerReady = false;

  // Progress (exposed for HUD)
  int worldNumber = 1;
  int levelNumber = 1;

  // Combo (exposed for HUD)
  int comboCount = 0;
  String comboLabel = '';
  DateTime _lastAction = DateTime(0);
  static const _comboWindow = Duration(milliseconds: 3000);

  // HUD
  late TextComponent energyText;
  late TextComponent turnText;
  late RectangleComponent divider;

  @override
  Color backgroundColor() => const Color(0xFF0D0A1A);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    final screenW = size.x;
    final screenH = size.y;

    // ── Layout math ──────────────────────────────────────────────────────
    const double hudHeight = 48;
    const double dividerH = 2;
    const double padding = 6;

    final double puzzleAreaH = (screenH / 2) - hudHeight - padding;
    final double combatAreaH = (screenH / 2) - dividerH - padding;

    // Fit the match-3 grid inside the puzzle area
    const int m3Rows = 7;
    const int m3Cols = 7;
    final double m3CellSize = ((screenW - padding * 2) / m3Cols).clamp(
      1,
      (puzzleAreaH / m3Rows).clamp(1, 999),
    );

    final double m3W = m3Cols * m3CellSize;
    final double m3X = (screenW - m3W) / 2;
    final double m3Y = hudHeight + padding;

    // Fit the combat grid inside the bottom half
    const int combatRows = 5;
    const int combatCols = 6;
    final double combatCellSize = ((screenW - padding * 2) / combatCols).clamp(
      1,
      (combatAreaH / combatRows).clamp(1, 999),
    );

    final double combatW = combatCols * combatCellSize;
    final double combatX = (screenW - combatW) / 2;
    final double combatY = screenH / 2 + dividerH + padding;

    // ── Puzzle Engine Routing ────────────────────────────────────────────
    if (puzzleType == 'Match3') {
      match3Engine = Match3Engine(rows: m3Rows, cols: m3Cols);
      match3Component = Match3Component(
        engine: match3Engine!,
        cellSize: m3CellSize,
      )..position = Vector2(m3X, m3Y);
      add(match3Component!);
    } else if (puzzleType == 'Block') {
      blockEngine = BlockPuzzleEngine(rows: m3Rows, cols: m3Cols);
      blockComponent = BlockPuzzleComponent(
        engine: blockEngine!,
        cellSize: m3CellSize,
      )..position = Vector2(m3X, m3Y);
      add(blockComponent!);
    } else if (puzzleType == 'Bubble') {
      // 11 rows by 8 cols fits roughly similar space but hex-packed
      bubbleEngine = BubbleEngine(rows: 11, cols: 8);
      bubbleComponent = BubbleComponent(
        engine: bubbleEngine!,
        cellSize: (screenW - padding * 2) / 8.5,
      )..position = Vector2(padding, hudHeight + padding);
      add(bubbleComponent!);
    } else if (puzzleType == 'Sudoku') {
      sudokuEngine = SudokuEngine();
      sudokuComponent = SudokuComponent(
        engine: sudokuEngine!,
        cellSize: (screenW - padding * 6) / 6,
      )..position = Vector2(padding * 3, hudHeight + padding * 3);
      add(sudokuComponent!);
    }

    // ── Combat ───────────────────────────────────────────────────────────
    combatGrid = CombatGrid(rows: combatRows, cols: combatCols);
    combatManager = CombatManager(grid: combatGrid);

    // Build Player Heroes from State
    _addHeroToGrid('Knight', UnitType.knight, 100, 15, 0, combatRows - 1);
    _addHeroToGrid('Archer', UnitType.archer, 80, 12, 2, combatRows - 1);
    _addHeroToGrid('Mage', UnitType.mage, 60, 25, 4, combatRows - 1);
    _addHeroToGrid('Tank', UnitType.knight, 150, 10, 1, combatRows - 1);

    // Initial enemy spawn
    _spawnEnemies();

    combatComponent = CombatGridComponent(
      gridState: combatGrid,
      manager: combatManager,
      cellSize: combatCellSize,
    )..position = Vector2(combatX, combatY);
    add(combatComponent);

    // ── Gameplay bridge: puzzle clears ──────────────────────────────────
    void handlePuzzleClear(int count) {
      _recordAction(count);
      combatManager.addEnergyFromPuzzle(count ~/ 3);
      combatManager.autoAttack(comboMultiplier: _multiplier());

      // Spawn particle burst in center of puzzle area
      Vector2 puzzlePos =
          match3Component?.position ??
          blockComponent?.position ??
          bubbleComponent?.position ??
          sudokuComponent?.position ??
          Vector2.zero();
      Vector2 puzzleSize =
          match3Component?.size ??
          blockComponent?.size ??
          bubbleComponent?.size ??
          sudokuComponent?.size ??
          Vector2.zero();

      add(
        MatchParticleEmitter.burst(
          position: puzzlePos + Vector2(puzzleSize.x / 2, puzzleSize.y / 2),
          color: _gemColor(count),
          count: 10 + count,
        ),
      );

      // Sweet Popup text feedback (Candy Crush style)
      if (count >= 4 || comboCount >= 2) {
        String popupText = 'SWEET!';
        if (comboCount >= 5)
          popupText = 'CHAOS!';
        else if (comboCount == 4)
          popupText = 'EPIC!';
        else if (comboCount == 3)
          popupText = 'TACTICAL!';
        else if (count >= 5)
          popupText = 'BRILLIANT!';
        else if (count == 4)
          popupText = 'TASTY!';

        final random = math.Random();
        add(
          SweetPopupComponent(
            text: popupText,
            position: Vector2(
              size.x / 2 + (random.nextDouble() * 60 - 30),
              size.y / 2 - 30 + (random.nextDouble() * 40 - 20),
            ),
          ),
        );
      }

      if (comboCount >= 3) {
        add(
          MatchParticleEmitter.comboBurst(
            position: Vector2(size.x / 2, size.y / 2),
            comboLevel: comboCount,
          ),
        );
      }

      onStateChanged?.call();
    }

    if (match3Engine != null) match3Engine!.onMatch = handlePuzzleClear;
    if (blockEngine != null) blockEngine!.onMatch = handlePuzzleClear;
    if (bubbleEngine != null) bubbleEngine!.onMatch = handlePuzzleClear;
    if (sudokuEngine != null) sudokuEngine!.onMatch = handlePuzzleClear;

    combatManager.onDamageTaken =
        (CombatUnit? attacker, CombatUnit target, int damage) {
          final hitPos = Vector2(
            combatComponent.position.x +
                target.col * combatCellSize +
                combatCellSize / 2,
            combatComponent.position.y +
                target.row * combatCellSize +
                combatCellSize / 2,
          );

          add(
            DamageTextComponent(
              text: '-$damage',
              position: hitPos.clone()..y -= combatCellSize / 2,
            ),
          );

          if (attacker != null) {
            add(
              MatchParticleEmitter.combatHit(
                position: hitPos,
                attackerType: attacker.type,
              ),
            );
          }
        };

    combatManager.onVictory = () {
      if (onVictory != null) {
        onVictory!();
      } else {
        // Fallback just in case: respawn
        levelNumber++;
        _spawnEnemies();
        // Refill puzzle board to avoid running out of matches across long sessions
        match3Engine?.initialize();
        blockEngine?.initialize();
        bubbleEngine?.initialize();
        sudokuEngine?.initialize();
        onStateChanged?.call();
      }
    };

    combatManagerReady = true;

    // ── HUD ──────────────────────────────────────────────────────────────
    // Divider line between puzzle and combat
    divider = RectangleComponent(
      position: Vector2(0, screenH / 2 - 1),
      size: Vector2(screenW, dividerH),
      paint: Paint()..color = const Color(0xFF5B3FA0),
    );
    add(divider);

    // Section labels
    add(
      TextComponent(
        text: '🧩 PUZZLE',
        position: Vector2(padding, m3Y - 20),
        textRenderer: TextPaint(
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF9B7EF8),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
    add(
      TextComponent(
        text: '⚔️ COMBAT',
        position: Vector2(padding, combatY - 20),
        textRenderer: TextPaint(
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFFFF6B6B),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );

    // Energy HUD
    energyText = TextComponent(
      text: '⚡ 0 / 10',
      position: Vector2(screenW / 2, 6),
      anchor: Anchor.topCenter,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 22,
          color: Colors.yellow,
          fontWeight: FontWeight.bold,
          shadows: [Shadow(color: Colors.deepPurple, blurRadius: 8)],
        ),
      ),
    );
    add(energyText);

    // Turn indicator
    turnText = TextComponent(
      text: 'YOUR TURN',
      position: Vector2(screenW - padding, 8),
      anchor: Anchor.topRight,
      textRenderer: TextPaint(
        style: const TextStyle(fontSize: 12, color: Color(0xFF88FF88)),
      ),
    );
    add(turnText);
  }

  void _addHeroToGrid(
    String name,
    UnitType type,
    int baseHp,
    int baseAtk,
    int col,
    int row,
  ) {
    if (heroRoster != null && !heroRoster!.isUnlocked(name)) return;

    int level = heroRoster?.getLevel(name) ?? 1;
    int finalHp = baseHp + (level * 10);
    int finalAtk = baseAtk + (level * 2);

    if (inventory != null) {
      final gear = inventory!.getEquipmentForHero(name);
      for (var item in gear) {
        finalHp += item.hpBonus;
        finalAtk += item.attackBonus;
      }
    }

    combatGrid.addUnit(
      CombatUnit(
        name: name,
        type: type,
        team: UnitTeam.player,
        maxHp: finalHp,
        attack: finalAtk,
        row: row,
        col: col,
      ),
    );
  }

  void _spawnEnemies() {
    // Basic scaling
    int hpScale = 50 + (levelNumber * 10);
    int atkScale = 5 + (levelNumber * 2);

    combatGrid.addUnit(
      CombatUnit(
        name: 'Slime',
        type: UnitType.slime,
        team: UnitTeam.enemy,
        maxHp: hpScale,
        attack: atkScale,
        row: 0,
        col: 1,
      ),
    );
    combatGrid.addUnit(
      CombatUnit(
        name: 'Goblin',
        type: UnitType.goblin,
        team: UnitTeam.enemy,
        maxHp: hpScale - 10,
        attack: atkScale + 3,
        row: 0,
        col: 3,
      ),
    );
    combatGrid.addUnit(
      CombatUnit(
        name: 'Orc',
        type: UnitType.orc,
        team: UnitTeam.enemy,
        maxHp: hpScale + 40,
        attack: atkScale + 5,
        row: 0,
        col: 5,
      ),
    );
  }

  void _recordAction(int count) {
    final now = DateTime.now();
    if (now.difference(_lastAction) < _comboWindow) {
      comboCount = (comboCount + 1).clamp(1, 5);
    } else {
      comboCount = 1;
    }
    _lastAction = now;
    comboLabel = _buildComboLabel();
  }

  String _buildComboLabel() {
    if (comboCount >= 5) return '🌟 CHAOS BURST!';
    if (comboCount >= 4) return '💥 COMBO x4';
    if (comboCount >= 3) return '🔥 COMBO x3';
    if (comboCount >= 2) return '⚡ COMBO x2';
    return '';
  }

  double _multiplier() {
    if (comboCount >= 5) return 4.0;
    if (comboCount >= 4) return 3.0;
    if (comboCount >= 3) return 2.0;
    if (comboCount >= 2) return 1.5;
    return 1.0;
  }

  Color _gemColor(int count) {
    if (count >= 10) return Colors.purple;
    if (count >= 6) return Colors.orange;
    if (count >= 4) return Colors.blue;
    return Colors.green;
  }

  double _hudRefreshAccum = 0;

  @override
  void update(double dt) {
    super.update(dt);
    if (!combatManagerReady) return;

    energyText.text = '⚡ ${combatManager.playerEnergy} / 10';
    final isPlayer = combatManager.currentState.name == 'playerTurn';
    turnText.text = isPlayer ? 'YOUR TURN' : 'ENEMY TURN';

    // Throttle Flutter HUD rebuild — notify at most 10x/sec
    _hudRefreshAccum += dt;
    if (_hudRefreshAccum >= 0.1) {
      _hudRefreshAccum = 0;
      onStateChanged?.call();
    }
  }
}
