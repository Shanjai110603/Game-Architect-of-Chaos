import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flame/game.dart';
import '../game/puzzle_realms_game.dart';
import 'game_hud.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late PuzzleRealmsGame _game;

  @override
  void initState() {
    super.initState();
    _game = PuzzleRealmsGame(onStateChanged: _scheduleHUDRefresh);
  }

  void _scheduleHUDRefresh() {
    // Use addPostFrameCallback to avoid calling setState during build
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  String _emojiForType(String typeName) {
    const map = {
      'knight': '⚔️',
      'archer': '🏹',
      'mage': '🧙',
      'tank': '🛡️',
      'paladin': '⚗️',
      'assassin': '🗡️',
      'alchemist': '🧪',
      'slime': '🦠',
      'goblin': '👺',
      'goblinScavenger': '👺',
      'orc': '👹',
      'stoneBeast': '🧿',
      'crystalWolf': '🐺',
    };
    return map[typeName] ?? '❓';
  }

  @override
  Widget build(BuildContext context) {
    final combatManager = _game.combatManagerReady ? _game.combatManager : null;
    final heroes =
        combatManager?.grid.units
            .where((u) => u.team.name == 'player')
            .map(
              (u) => HeroHPBar(
                name: u.name,
                emoji: _emojiForType(u.type.name),
                hp: u.hp,
                maxHp: u.maxHp,
              ),
            )
            .toList() ??
        [];

    final enemies =
        combatManager?.grid.units
            .where((u) => u.team.name == 'enemy')
            .map(
              (u) => HeroHPBar(
                name: u.name,
                emoji: _emojiForType(u.type.name),
                hp: u.hp,
                maxHp: u.maxHp,
              ),
            )
            .toList() ??
        [];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Flame Game Canvas ────────────────
          Positioned.fill(child: GameWidget<PuzzleRealmsGame>(game: _game)),

          // ── Animated HUD Overlay ─────────────
          Positioned.fill(
            child: IgnorePointer(
              // Only block hero/enemy bar taps but let puzzle board through
              ignoring: false,
              child: GameHUD(
                energy: combatManager?.playerEnergy ?? 0,
                maxEnergy: 200,
                combo: _game.comboCount,
                comboLabel: _game.comboLabel,
                worldNumber: _game.worldNumber,
                levelNumber: _game.levelNumber,
                isPlayerTurn: combatManager?.currentState.name == 'playerTurn',
                heroes: heroes,
                enemies: enemies,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
