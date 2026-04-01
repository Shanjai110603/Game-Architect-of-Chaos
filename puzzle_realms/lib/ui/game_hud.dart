import 'package:flutter/material.dart';

/// Premium animated HUD overlay shown over the game canvas.
/// Displays: energy fill bar, combo multiplier, world/level, turn indicator.
/// Inspired by Puzzle Quest 3 HUD design.
class GameHUD extends StatefulWidget {
  final int energy;
  final int maxEnergy;
  final int combo;
  final String comboLabel;
  final int worldNumber;
  final int levelNumber;
  final bool isPlayerTurn;
  final List<HeroHPBar> heroes;
  final List<HeroHPBar> enemies;

  const GameHUD({
    super.key,
    required this.energy,
    required this.maxEnergy,
    required this.combo,
    required this.comboLabel,
    required this.worldNumber,
    required this.levelNumber,
    required this.isPlayerTurn,
    required this.heroes,
    required this.enemies,
  });

  @override
  State<GameHUD> createState() => _GameHUDState();
}

class _GameHUDState extends State<GameHUD> with TickerProviderStateMixin {
  late AnimationController _energyCtrl;
  late AnimationController _comboPulseCtrl;
  late Animation<double> _comboPulse;
  late AnimationController _turnCtrl;
  late Animation<double> _turnFade;

  double _prevEnergyPct = 0;

  @override
  void initState() {
    super.initState();
    _energyCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _comboPulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..repeat(reverse: true);
    _comboPulse = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _comboPulseCtrl, curve: Curves.easeInOut),
    );
    _turnCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _turnFade = CurvedAnimation(parent: _turnCtrl, curve: Curves.easeIn);
    _turnCtrl.forward();
  }

  @override
  void didUpdateWidget(GameHUD old) {
    super.didUpdateWidget(old);
    if (old.energy != widget.energy) {
      _prevEnergyPct = old.energy / old.maxEnergy;
      _energyCtrl.forward(from: 0);
    }
    if (old.isPlayerTurn != widget.isPlayerTurn) {
      _turnCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _energyCtrl.dispose();
    _comboPulseCtrl.dispose();
    _turnCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final energyPct = (widget.energy / widget.maxEnergy).clamp(0.0, 1.0);
    final hasCombo = widget.combo >= 2;

    return Stack(
      children: [
        // ── Top bar ─────────────────────────────────────────────────────
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xCC0A0618), Color(0x000A0618)],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Row(
                children: [
                  // World / Level chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A0E3A),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF5B3FA0),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'W${widget.worldNumber} · L${widget.levelNumber}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9B7EF8),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Energy bar
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('⚡', style: TextStyle(fontSize: 12)),
                            Text(
                              '${widget.energy} / ${widget.maxEnergy}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white60,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        AnimatedBuilder(
                          animation: _energyCtrl,
                          builder: (_, __) {
                            final displayPct =
                                _prevEnergyPct +
                                (_energyCtrl.value *
                                    (energyPct - _prevEnergyPct));
                            return Stack(
                              children: [
                                Container(
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Colors.black45,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                FractionallySizedBox(
                                  widthFactor: displayPct,
                                  child: Container(
                                    height: 8,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      gradient: LinearGradient(
                                        colors: displayPct > 0.8
                                            ? [Colors.yellow, Colors.orange]
                                            : [
                                                const Color(0xFF6B35E8),
                                                const Color(0xFFAA60FF),
                                              ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(
                                            0xFF9B7EF8,
                                          ).withValues(alpha: 0.5),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Turn indicator
                  FadeTransition(
                    opacity: _turnFade,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: widget.isPlayerTurn
                            ? const Color(0xFF0A2A1A)
                            : const Color(0xFF2A0A0A),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: widget.isPlayerTurn
                              ? Colors.greenAccent
                              : Colors.redAccent,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        widget.isPlayerTurn ? '🟢 YOUR TURN' : '🔴 ENEMY',
                        style: TextStyle(
                          fontSize: 10,
                          color: widget.isPlayerTurn
                              ? Colors.greenAccent
                              : Colors.redAccent,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── Combo burst text (Puzzle Quest-style) ───────────────────────
        if (hasCombo)
          Positioned(
            top: MediaQuery.of(context).size.height * 0.5 - 30,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: AnimatedBuilder(
                  animation: _comboPulse,
                  builder: (_, child) =>
                      Transform.scale(scale: _comboPulse.value, child: child),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _comboColor(widget.combo).withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: _comboColor(widget.combo),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: Text(
                      widget.comboLabel,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

        // ── Hero HP bars (bottom strip) ─────────────────────────────────
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0xDD0A0618), Color(0x000A0618)],
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ...widget.heroes.map(
                    (h) => _HeroBar(hero: h, isPlayer: true),
                  ),
                  if (widget.heroes.isNotEmpty && widget.enemies.isNotEmpty)
                    Container(width: 1, height: 40, color: Colors.white12),
                  ...widget.enemies.map(
                    (h) => _HeroBar(hero: h, isPlayer: false),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _comboColor(int combo) {
    if (combo >= 5) return Colors.purple;
    if (combo >= 4) return Colors.deepOrange;
    if (combo >= 3) return Colors.orange;
    return Colors.blue;
  }
}

class _HeroBar extends StatelessWidget {
  final HeroHPBar hero;
  final bool isPlayer;
  const _HeroBar({required this.hero, required this.isPlayer});

  @override
  Widget build(BuildContext context) {
    final pct = (hero.hp / hero.maxHp).clamp(0.0, 1.0);
    final barColor = isPlayer
        ? (pct > 0.5
              ? Colors.greenAccent
              : pct > 0.25
              ? Colors.orange
              : Colors.red)
        : Colors.redAccent;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(hero.emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 2),
        SizedBox(
          width: 40,
          height: 4,
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              FractionallySizedBox(
                widthFactor: pct,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(
          '${hero.hp}',
          style: const TextStyle(fontSize: 9, color: Colors.white54),
        ),
      ],
    );
  }
}

class HeroHPBar {
  final String name;
  final String emoji;
  final int hp;
  final int maxHp;
  const HeroHPBar({
    required this.name,
    required this.emoji,
    required this.hp,
    required this.maxHp,
  });
}
