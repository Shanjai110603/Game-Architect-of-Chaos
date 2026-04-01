import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'combat_grid.dart';
import 'combat_unit.dart';
import 'combat_manager.dart';

class CombatGridComponent extends PositionComponent with TapCallbacks {
  final CombatGrid gridState;
  final CombatManager manager;
  final double cellSize;

  CombatUnit? _selectedUnit;

  CombatGridComponent({
    required this.gridState,
    required this.manager,
    this.cellSize = 40.0,
  }) {
    size = Vector2(gridState.cols * cellSize, gridState.rows * cellSize);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Draw grid lines
    final paintGrid = Paint()
      ..color = Colors.white30
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int r = 0; r <= gridState.rows; r++) {
      canvas.drawLine(
        Offset(0, r * cellSize),
        Offset(gridState.cols * cellSize, r * cellSize),
        paintGrid,
      );
    }
    for (int c = 0; c <= gridState.cols; c++) {
      canvas.drawLine(
        Offset(c * cellSize, 0),
        Offset(c * cellSize, gridState.rows * cellSize),
        paintGrid,
      );
    }

    // Draw movement highlights if a unit is selected
    if (_selectedUnit != null && _selectedUnit!.team == UnitTeam.player) {
      final validMoves = _selectedUnit!.getValidMoves(
        gridState.rows,
        gridState.cols,
      );
      final highlightPaint = Paint()
        ..color = Colors.green.withValues(alpha: 0.3)
        ..style = PaintingStyle.fill;

      for (var target in validMoves) {
        // Ensure no other unit is on the target square (simplistic check)
        if (gridState.getUnitAt(target.dx.toInt(), target.dy.toInt()) == null) {
          canvas.drawRect(
            Rect.fromLTWH(
              target.dy * cellSize,
              target.dx * cellSize,
              cellSize,
              cellSize,
            ),
            highlightPaint,
          );
        }
      }
    }

    // Draw units
    for (var unit in gridState.units) {
      Color teamColor = unit.team == UnitTeam.player ? Colors.blue : Colors.red;
      bool isSelected = _selectedUnit == unit;

      // Draw unit Emoji
      String emoji = "❓";
      switch (unit.type) {
        case UnitType.knight:
          emoji = "⚔️";
          break;
        case UnitType.archer:
          emoji = "🏹";
          break;
        case UnitType.mage:
          emoji = "🧙";
          break;
        case UnitType.tank:
          emoji = "🛡️";
          break;
        case UnitType.paladin:
          emoji = "⚗️";
          break;
        case UnitType.assassin:
          emoji = "🗡️";
          break;
        case UnitType.alchemist:
          emoji = "🧪";
          break;
        case UnitType.slime:
          emoji = "🦠";
          break;
        case UnitType.goblinScavenger:
          emoji = "👺";
          break;
        case UnitType.stoneBeast:
          emoji = "🧿";
          break;
        case UnitType.crystalWolf:
          emoji = "🐺";
          break;
        case UnitType.gemSpirit:
          emoji = "✨";
          break;
        case UnitType.energyConstruct:
          emoji = "⚡";
          break;
        case UnitType.seaSpirit:
          emoji = "🗿";
          break;
        case UnitType.corruptedFish:
          emoji = "🐠";
          break;
        case UnitType.stormCreature:
          emoji = "🌪️";
          break;
        case UnitType.stoneGuardian:
          emoji = "📯";
          break;
        case UnitType.gemQueen:
          emoji = "👑";
          break;
        case UnitType.leviathan:
          emoji = "🐳";
          break;
        case UnitType.numberOracle:
          emoji = "🔮";
          break;
        case UnitType.chaosArchitect:
          emoji = "🔁";
          break;
        case UnitType.goblin:
          emoji = "👺";
          break;
        case UnitType.orc:
          emoji = "👹";
          break;
        case UnitType.wizard:
          emoji = "🪄";
          break;
        case UnitType.dragon:
          emoji = "🐉";
          break;
      }

      // Draw faint glow
      canvas.drawCircle(
        Offset(
          unit.col * cellSize + cellSize / 2,
          unit.row * cellSize + cellSize / 2,
        ),
        cellSize / 2.5,
        Paint()
          ..color = teamColor.withValues(alpha: 0.2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: emoji,
          style: TextStyle(fontSize: cellSize * 0.6),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          unit.col * cellSize + (cellSize - textPainter.width) / 2,
          unit.row * cellSize + (cellSize - textPainter.height) / 2 - 4,
        ),
      );

      if (isSelected) {
        final selectPaint = Paint()
          ..color = Colors.yellow
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawRect(
          Rect.fromLTWH(
            unit.col * cellSize,
            unit.row * cellSize,
            cellSize,
            cellSize,
          ),
          selectPaint,
        );
      }

      // Also draw level badge for player heroes
      if (unit.team == UnitTeam.player) {
        final lvlPainter = TextPainter(
          text: TextSpan(
            text: 'Lv${unit.level}',
            style: TextStyle(
              fontSize: cellSize * 0.22,
              color: Colors.cyanAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        lvlPainter.layout();
        lvlPainter.paint(
          canvas,
          Offset(unit.col * cellSize + 2, unit.row * cellSize + 2),
        );
      }
      final hpBarBorder = Paint()..color = Colors.black;
      final hpBarFill = Paint()..color = Colors.greenAccent;

      double hpPct = unit.hp / unit.maxHp;
      Rect hpRectBorder = Rect.fromLTWH(
        unit.col * cellSize + 5,
        unit.row * cellSize + cellSize - 8,
        cellSize - 10,
        4,
      );
      Rect hpRectFill = Rect.fromLTWH(
        unit.col * cellSize + 5,
        unit.row * cellSize + cellSize - 8,
        (cellSize - 10) * hpPct,
        4,
      );

      canvas.drawRect(hpRectBorder, hpBarBorder);
      canvas.drawRect(hpRectFill, hpBarFill);
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (manager.currentState != TurnState.playerTurn) return;

    final localPosition = event.localPosition;
    int col = (localPosition.x / cellSize).floor();
    int row = (localPosition.y / cellSize).floor();

    final clickedUnit = gridState.getUnitAt(row, col);

    if (_selectedUnit != null &&
        _selectedUnit!.team == UnitTeam.player &&
        clickedUnit == null) {
      if (manager.canUnitAct(_selectedUnit!)) {
        final validMoves = _selectedUnit!.getValidMoves(
          gridState.rows,
          gridState.cols,
        );
        for (var target in validMoves) {
          if (target.dx.toInt() == row && target.dy.toInt() == col) {
            manager.executePlayerAction(_selectedUnit!, row, col);
            _selectedUnit = null; // Deselect after moving
            return;
          }
        }
      }
    }

    if (clickedUnit != null && clickedUnit.team == UnitTeam.player) {
      _selectedUnit = clickedUnit;
    }
  }
}
