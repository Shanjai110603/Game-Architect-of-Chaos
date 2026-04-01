import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../ui/story_screen.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with TickerProviderStateMixin {
  late AnimationController _titleCtrl;
  late AnimationController _starCtrl;
  late Animation<double> _titleFade;
  late Animation<double> _titleSlide;
  late Animation<double> _starAnim;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _titleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _starCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _titleFade = CurvedAnimation(parent: _titleCtrl, curve: Curves.easeIn);
    _titleSlide = Tween<double>(
      begin: 40,
      end: 0,
    ).animate(CurvedAnimation(parent: _titleCtrl, curve: Curves.easeOutCubic));
    _starAnim = _starCtrl;

    _titleCtrl.forward();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _starCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0A1A),
      body: Stack(
        children: [
          // Animated star field background
          AnimatedBuilder(
            animation: _starAnim,
            builder: (context, _) => CustomPaint(
              painter: _StarFieldPainter(_starAnim.value),
              child: const SizedBox.expand(),
            ),
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),

                // World name
                FadeTransition(
                  opacity: _titleFade,
                  child: const Text(
                    'LOGICIA',
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 8,
                      color: Color(0xFF9B7EF8),
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Main title
                FadeTransition(
                  opacity: _titleFade,
                  child: AnimatedBuilder(
                    animation: _titleSlide,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, _titleSlide.value),
                      child: child,
                    ),
                    child: Text(
                      'PUZZLE REALMS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                        foreground: Paint()
                          ..shader = const LinearGradient(
                            colors: [Color(0xFFE8D5FF), Color(0xFF9B7EF8)],
                          ).createShader(const Rect.fromLTWH(0, 0, 300, 50)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                FadeTransition(
                  opacity: _titleFade,
                  child: const Text(
                    'ARCHITECTS OF CHAOS',
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 5,
                      color: Color(0xFFFF6B6B),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const Spacer(flex: 2),

                // Lore tagline
                FadeTransition(
                  opacity: _titleFade,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      '"The Puzzle Matrix shattered.\nOnly a Strategist can restore balance."',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.5),
                        fontStyle: FontStyle.italic,
                        height: 1.6,
                      ),
                    ),
                  ),
                ),

                const Spacer(flex: 2),

                // Puzzle force icons
                FadeTransition(
                  opacity: _titleFade,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      _PuzzleForceIcon('🧱', 'Blocks'),
                      SizedBox(width: 20),
                      _PuzzleForceIcon('💎', 'Gems'),
                      SizedBox(width: 20),
                      _PuzzleForceIcon('🫧', 'Bubbles'),
                      SizedBox(width: 20),
                      _PuzzleForceIcon('🔢', 'Numbers'),
                    ],
                  ),
                ),

                const Spacer(flex: 2),

                // Start button
                FadeTransition(
                  opacity: _titleFade,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) =>
                            const StoryScreen(worldNumber: 1),
                        transitionsBuilder: (_, anim, __, child) =>
                            FadeTransition(opacity: anim, child: child),
                        transitionDuration: const Duration(milliseconds: 600),
                      ),
                    ),
                    child: Container(
                      width: 220,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6B35E8), Color(0xFFAA60FF)],
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF9B7EF8,
                            ).withValues(alpha: 0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          '⚔️  BEGIN THE QUEST',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Version
                Text(
                  'World 1 — Forest of Blocks',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),

                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PuzzleForceIcon extends StatelessWidget {
  final String emoji;
  final String label;
  const _PuzzleForceIcon(this.emoji, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withValues(alpha: 0.4),
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _StarFieldPainter extends CustomPainter {
  final double progress;
  _StarFieldPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    // Deterministic star positions
    final stars = [
      [0.12, 0.08],
      [0.34, 0.15],
      [0.67, 0.05],
      [0.89, 0.22],
      [0.45, 0.35],
      [0.23, 0.52],
      [0.78, 0.44],
      [0.56, 0.68],
      [0.91, 0.73],
      [0.08, 0.81],
      [0.37, 0.88],
      [0.62, 0.92],
      [0.74, 0.17],
      [0.19, 0.29],
      [0.50, 0.55],
      [0.83, 0.60],
      [0.28, 0.72],
      [0.15, 0.94],
      [0.95, 0.40],
      [0.42, 0.12],
    ];
    for (int i = 0; i < stars.length; i++) {
      final twinkle = (0.4 + 0.6 * ((progress + i * 0.05) % 1.0)).clamp(
        0.1,
        1.0,
      );
      paint.color = Colors.white.withValues(alpha: twinkle);
      final r = (i % 3 == 0) ? 2.0 : 1.2;
      canvas.drawCircle(
        Offset(stars[i][0] * size.width, stars[i][1] * size.height),
        r,
        paint,
      );
    }

    // Faint nebula glow
    final nebulaL = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFF6B35E8).withValues(alpha: 0.15),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.3, size.height * 0.4),
              radius: size.width * 0.5,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.4),
      size.width * 0.5,
      nebulaL,
    );
    final nebulaR = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFFF6B6B).withValues(alpha: 0.08),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.8, size.height * 0.7),
              radius: size.width * 0.4,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * 0.8, size.height * 0.7),
      size.width * 0.4,
      nebulaR,
    );
  }

  @override
  bool shouldRepaint(_StarFieldPainter old) => old.progress != progress;
}
