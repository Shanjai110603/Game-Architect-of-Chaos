import 'dart:async';
import 'package:flutter/material.dart';
import 'map_hub_screen.dart';

/// Story intro screen shown before each world.
/// Displays the GDD narrative text with typewriter animation and character portrait.
class StoryScreen extends StatefulWidget {
  final int worldNumber;
  const StoryScreen({super.key, this.worldNumber = 1});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen>
    with TickerProviderStateMixin {
  late final List<_StoryBeat> _beats;
  int _currentBeat = 0;
  String _displayedText = '';
  Timer? _typeTimer;
  bool _textComplete = false;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _beats = _buildBeats(widget.worldNumber);

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _startBeat();
  }

  List<_StoryBeat> _buildBeats(int world) {
    switch (world) {
      case 1:
        return [
          _StoryBeat(
            speaker: 'NARRATOR',
            text:
                'The realm of Logicia once flourished under the Puzzle Matrix — four primal forces that governed all reality.',
            speakerColor: const Color(0xFF9B7EF8),
            icon: '📜',
          ),
          _StoryBeat(
            speaker: 'NARRATOR',
            text:
                'But an unknown corruption consumed the Architect — the guardian of balance — and shattered the Matrix into chaos.',
            speakerColor: const Color(0xFF9B7EF8),
            icon: '💀',
          ),
          _StoryBeat(
            speaker: 'THE ELDER',
            text:
                '"You are the last hope, Strategist. The Forest of Blocks has turned to stone. The creatures have gone mad."',
            speakerColor: const Color(0xFF88DDAA),
            icon: '🧙',
          ),
          _StoryBeat(
            speaker: 'THE STRATEGIST',
            text:
                '"Then I will restore the Block Force. The Stone Guardian will fall — one puzzle at a time."',
            speakerColor: const Color(0xFF88AAFF),
            icon: '⚔️',
          ),
        ];
      case 2:
        return [
          _StoryBeat(
            speaker: 'NARRATOR',
            text:
                'The Crystal Cities of the Gem Kingdom once sparkled with magical energy. Now they burn with unstable power.',
            speakerColor: const Color(0xFF9B7EF8),
            icon: '💎',
          ),
          _StoryBeat(
            speaker: 'GEM SPIRIT',
            text:
                '"The Gem Queen has gone mad. She overloads every crystal in her path. The city will collapse!"',
            speakerColor: const Color(0xFFFF88CC),
            icon: '✨',
          ),
        ];
      default:
        return [
          _StoryBeat(
            speaker: 'NARRATOR',
            text:
                'A new challenge awaits. The Puzzle Matrix grows more corrupted with every step.',
            speakerColor: const Color(0xFF9B7EF8),
            icon: '🌑',
          ),
        ];
    }
  }

  void _startBeat() {
    _displayedText = '';
    _textComplete = false;
    _fadeCtrl.forward(from: 0);
    final fullText = _beats[_currentBeat].text;
    int charIdx = 0;
    _typeTimer?.cancel();
    _typeTimer = Timer.periodic(const Duration(milliseconds: 28), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (charIdx < fullText.length) {
          _displayedText += fullText[charIdx++];
        } else {
          _textComplete = true;
          t.cancel();
        }
      });
    });
  }

  void _nextBeat() {
    if (!_textComplete) {
      // Skip typewriter — show full text immediately
      _typeTimer?.cancel();
      setState(() {
        _displayedText = _beats[_currentBeat].text;
        _textComplete = true;
      });
      return;
    }

    if (_currentBeat < _beats.length - 1) {
      setState(() => _currentBeat++);
      _startBeat();
    } else {
      // Story done — go to map hub
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) =>
              MapHubScreen(worldNumber: widget.worldNumber),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  @override
  void dispose() {
    _typeTimer?.cancel();
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final beat = _beats[_currentBeat];
    final isLast = _currentBeat == _beats.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFF080614),
      body: GestureDetector(
        onTap: _nextBeat,
        child: Stack(
          children: [
            // Cosmic bg
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.6),
                  radius: 1.2,
                  colors: [Color(0xFF1A0E3A), Color(0xFF080614)],
                ),
              ),
            ),

            // World title top
            Positioned(
              top: 48,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'WORLD ${widget.worldNumber}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF5B3FA0),
                    letterSpacing: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Speaker portrait
            Positioned(
              top: 80,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: beat.speakerColor, width: 2),
                        color: beat.speakerColor.withValues(alpha: 0.1),
                        boxShadow: [
                          BoxShadow(
                            color: beat.speakerColor.withValues(alpha: 0.3),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          beat.icon,
                          style: const TextStyle(fontSize: 40),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      beat.speaker,
                      style: TextStyle(
                        fontSize: 13,
                        color: beat.speakerColor,
                        letterSpacing: 3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Dialogue box
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0A1A).withValues(alpha: 0.95),
                  border: Border(
                    top: BorderSide(
                      color: beat.speakerColor.withValues(alpha: 0.4),
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayedText,
                      style: const TextStyle(
                        fontSize: 17,
                        color: Colors.white,
                        height: 1.65,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Beat progress dots
                        Row(
                          children: List.generate(
                            _beats.length,
                            (i) => Container(
                              width: i == _currentBeat ? 18 : 6,
                              height: 6,
                              margin: const EdgeInsets.only(right: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                                color: i == _currentBeat
                                    ? beat.speakerColor
                                    : Colors.white24,
                              ),
                            ),
                          ),
                        ),
                        // Next button
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: beat.speakerColor),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isLast && _textComplete
                                ? '⚔️ BEGIN BATTLE'
                                : 'TAP TO CONTINUE ▶',
                            style: TextStyle(
                              fontSize: 12,
                              color: beat.speakerColor,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Skip label top right
            Positioned(
              top: 46,
              right: 20,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) =>
                        MapHubScreen(worldNumber: widget.worldNumber),
                  ),
                ),
                child: Text(
                  'SKIP ⟫',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.3),
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryBeat {
  final String speaker;
  final String text;
  final Color speakerColor;
  final String icon;
  const _StoryBeat({
    required this.speaker,
    required this.text,
    required this.speakerColor,
    required this.icon,
  });
}
