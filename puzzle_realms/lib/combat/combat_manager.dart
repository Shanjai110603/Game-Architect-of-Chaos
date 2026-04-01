import 'combat_grid.dart';
import 'combat_unit.dart';

enum TurnState { playerTurn, enemyTurn, resolving }

class CombatManager {
  final CombatGrid grid;
  TurnState currentState = TurnState.playerTurn;
  int playerEnergy = 0;
  Function(CombatUnit? attacker, CombatUnit target, int damage)? onDamageTaken;
  Function(CombatUnit killed, bool didLevelUp)? onUnitKilled;
  Function()? onVictory;
  Function()? onDefeat;
  bool isAttacking = false;

  CombatManager({required this.grid});

  void addEnergyFromPuzzle(int comboLevel) {
    if (currentState != TurnState.playerTurn) return;

    // Simplistic combo math
    playerEnergy += (10 * comboLevel);
  }

  bool canUnitAct(CombatUnit unit) {
    if (unit.team == UnitTeam.player && currentState == TurnState.playerTurn) {
      return playerEnergy >= 10; // 10 energy to act
    }
    return false;
  }

  void executePlayerAction(CombatUnit unit, int targetRow, int targetCol) {
    if (!canUnitAct(unit)) return;

    // Check if attacking an enemy or just moving
    CombatUnit? targetUnit = grid.getUnitAt(targetRow, targetCol);

    if (targetUnit != null && targetUnit.team == UnitTeam.enemy) {
      // Attack
      targetUnit.hp -= unit.attack;
      if (onDamageTaken != null) onDamageTaken!(unit, targetUnit, unit.attack);
      if (targetUnit.hp <= 0) {
        grid.units.remove(targetUnit);
      }
    } else {
      // Move
      grid.moveUnit(unit, targetRow, targetCol);
    }

    playerEnergy -= 10;
  }

  Future<void> autoAttack({double comboMultiplier = 1.0}) async {
    if (currentState != TurnState.playerTurn) return;
    if (isAttacking) return;
    isAttacking = true;

    while (playerEnergy >= 10) {
      var players = grid.units.where((u) => u.team == UnitTeam.player).toList();
      var enemies = grid.units.where((u) => u.team == UnitTeam.enemy).toList();

      if (players.isEmpty || enemies.isEmpty) {
        if (enemies.isEmpty && onVictory != null) {
          onVictory!();
        } else if (players.isEmpty && onDefeat != null) {
          onDefeat!();
        }
        break;
      }

      var attacker = players.first;
      var target = enemies.first;

      // Calculate damage with modifier
      int dmg = (attacker.attack * comboMultiplier).toInt();
      target.hp -= dmg;
      if (onDamageTaken != null) onDamageTaken!(attacker, target, dmg);

      if (target.hp <= 0) {
        grid.units.remove(target);
        if (onUnitKilled != null) onUnitKilled!(target, false);
      }

      playerEnergy -= 10;
      await Future.delayed(
        const Duration(milliseconds: 300),
      ); // Animation delay
    }

    // Double check win state if loop naturally exited and enemies are dead
    if (grid.units.where((u) => u.team == UnitTeam.enemy).isEmpty) {
      if (onVictory != null) onVictory!();
    }

    isAttacking = false;
  }

  void endPlayerTurn() {
    currentState = TurnState.enemyTurn;
    _executeEnemyAI();
  }

  Future<void> _executeEnemyAI() async {
    // Collect enemies
    var enemies = grid.units.where((u) => u.team == UnitTeam.enemy).toList();

    for (var enemy in enemies) {
      // Find nearest player
      CombatUnit? nearestPlayer;
      int minDistance = 9999;

      var players = grid.units.where((u) => u.team == UnitTeam.player);
      for (var player in players) {
        int dist =
            (enemy.row - player.row).abs() + (enemy.col - player.col).abs();
        if (dist < minDistance) {
          minDistance = dist;
          nearestPlayer = player;
        }
      }

      if (nearestPlayer != null) {
        // If adjacent, attack
        if (minDistance == 1) {
          nearestPlayer.hp -= enemy.attack;
          if (onDamageTaken != null)
            onDamageTaken!(enemy, nearestPlayer, enemy.attack);
          if (nearestPlayer.hp <= 0) {
            grid.units.remove(nearestPlayer);
          }
        } else {
          // Simplistic naive pathfinding: step toward the nearest player
          int stepRow = enemy.row;
          int stepCol = enemy.col;

          if (enemy.row < nearestPlayer.row) {
            stepRow++;
          } else if (enemy.row > nearestPlayer.row) {
            stepRow--;
          } else if (enemy.col < nearestPlayer.col) {
            stepCol++;
          } else if (enemy.col > nearestPlayer.col) {
            stepCol--;
          }

          if (grid.getUnitAt(stepRow, stepCol) == null) {
            grid.moveUnit(enemy, stepRow, stepCol);
          }
        }
      }

      // Artificial delay for visualization in actual game loop
      await Future.delayed(const Duration(milliseconds: 300));
    }

    currentState = TurnState.playerTurn;
  }
}
