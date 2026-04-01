import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/puzzle_realms_game.dart';
import 'package:flame/game.dart';
import 'base_screen.dart';
import 'inventory_screen.dart';
import '../state/hero_roster_provider.dart';
import '../state/inventory_provider.dart';

/// Represents a location on the Overworld Map
class MapNode {
  final int id;
  final String name;
  final String puzzleType; // 'Match3', 'Block', 'Bubble', 'Sudoku'
  final Offset position; // Normalized coordinates (0.0 to 1.0)
  final List<int> connections;
  bool isUnlocked;
  bool isCompleted;

  MapNode({
    required this.id,
    required this.name,
    required this.puzzleType,
    required this.position,
    required this.connections,
    this.isUnlocked = false,
    this.isCompleted = false,
  });
}

class MapHubScreen extends StatefulWidget {
  final int worldNumber;

  const MapHubScreen({super.key, required this.worldNumber});

  @override
  State<MapHubScreen> createState() => _MapHubScreenState();
}

class _MapHubScreenState extends State<MapHubScreen> {
  // Hardcoded nodes for World 1 (Forest of Blocks)
  final List<MapNode> _nodes = [
    MapNode(
      id: 1,
      name: 'Forest Edge',
      puzzleType: 'Match3',
      position: const Offset(0.2, 0.8),
      connections: [2],
      isUnlocked: true,
    ),
    MapNode(
      id: 2,
      name: 'Goblin Camp',
      puzzleType: 'Block',
      position: const Offset(0.4, 0.6),
      connections: [1, 3],
    ),
    MapNode(
      id: 3,
      name: 'Deep Thicket',
      puzzleType: 'Bubble',
      position: const Offset(0.7, 0.7),
      connections: [2, 4],
    ),
    MapNode(
      id: 4,
      name: 'Temple of Numbers',
      puzzleType: 'Sudoku',
      position: const Offset(0.8, 0.4),
      connections: [3, 5],
    ),
    MapNode(
      id: 5,
      name: 'Boss: Ent King',
      puzzleType: 'Match3',
      position: const Offset(0.5, 0.2),
      connections: [4],
    ),
  ];

  MapNode? _selectedNode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0A1A),
      body: SafeArea(
        child: Stack(
          children: [
            // Deep background
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.5),
                  radius: 1.5,
                  colors: [const Color(0xFF2A1B54), const Color(0xFF0D0A1A)],
                ),
              ),
            ),

            // Map Drawing Area
            LayoutBuilder(
              builder: (context, constraints) {
                return CustomPaint(
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                  painter: _MapPathPainter(nodes: _nodes),
                  child: Stack(
                    children: _nodes
                        .map((node) => _buildNodeWidget(node, constraints))
                        .toList(),
                  ),
                );
              },
            ),

            // Top Header
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Text(
                    'World ${widget.worldNumber}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(width: 48), // Balance for back button
                ],
              ),
            ),

            // Bottom Panel for Selected Node
            if (_selectedNode != null)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildNodeDetailsPanel(),
              ),
          ],
        ),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'baseBtn',
            backgroundColor: Colors.amber,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const BaseScreen()),
              );
            },
            icon: const Icon(Icons.account_balance, color: Colors.black),
            label: const Text(
              'BASE CAMP',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          FloatingActionButton.extended(
            heroTag: 'armoryBtn',
            backgroundColor: Colors.blueAccent,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const InventoryScreen(),
                ),
              );
            },
            icon: const Icon(Icons.shield, color: Colors.white),
            label: const Text(
              'ARMORY',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNodeWidget(MapNode node, BoxConstraints constraints) {
    final x = node.position.dx * constraints.maxWidth;
    final y = node.position.dy * constraints.maxHeight;
    final isSelected = _selectedNode == node;

    Color nodeColor = Colors.grey.shade800;
    if (node.isCompleted)
      nodeColor = const Color(0xFF88FF88);
    else if (node.isUnlocked)
      nodeColor = const Color(0xFFFF6B6B);

    IconData icon = Icons.lock;
    if (node.puzzleType == 'Match3') icon = Icons.diamond;
    if (node.puzzleType == 'Block') icon = Icons.grid_view;
    if (node.puzzleType == 'Bubble') icon = Icons.bubble_chart;
    if (node.puzzleType == 'Sudoku') icon = Icons.border_clear;

    return Positioned(
      left: x - 30, // Center offset
      top: y - 30,
      child: GestureDetector(
        onTap: () {
          if (node.isUnlocked || node.isCompleted) {
            setState(() => _selectedNode = node);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: nodeColor,
            border: Border.all(
              color: isSelected ? Colors.white : Colors.black54,
              width: isSelected ? 4 : 2,
            ),
            boxShadow: [
              if (isSelected || node.isUnlocked)
                BoxShadow(
                  color: nodeColor.withOpacity(0.6),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
            ],
          ),
          child: Icon(
            node.isUnlocked || node.isCompleted ? icon : Icons.lock,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }

  Widget _buildNodeDetailsPanel() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF1A153A),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 20,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _selectedNode!.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Mode: ${_selectedNode!.puzzleType} Engine',
            style: const TextStyle(color: Color(0xFF9B7EF8), fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B6B),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () {
              final heroRoster = context.read<HeroRosterProvider>();
              final inventory = context.read<InventoryProvider>();

              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (ctx) => Scaffold(
                    body: GameWidget(
                      game: PuzzleRealmsGame(
                        puzzleType: _selectedNode!.puzzleType,
                        heroRoster: heroRoster,
                        inventory: inventory,
                        onStateChanged: () {},
                        onVictory: () {
                          showDialog(
                            context: ctx,
                            barrierDismissible: false,
                            builder: (dialogCtx) => AlertDialog(
                              backgroundColor: const Color(0xFF1A1A2E),
                              title: const Text(
                                'VICTORY!',
                                style: TextStyle(
                                  color: Colors.yellow,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              content: const Text(
                                'You defeated the enemies and gathered the energy!',
                                style: TextStyle(color: Colors.white),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(
                                      dialogCtx,
                                    ).pop(); // close dialog
                                    Navigator.of(
                                      ctx,
                                    ).pop(); // pop out of game screen back to map
                                  },
                                  child: const Text(
                                    'Return to Hub',
                                    style: TextStyle(
                                      color: Colors.greenAccent,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
            child: const Text(
              'ENTER BATTLE',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPathPainter extends CustomPainter {
  final List<MapNode> nodes;
  _MapPathPainter({required this.nodes});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Map<int, MapNode> nodeMap = {for (var n in nodes) n.id: n};

    for (var node in nodes) {
      final startX = node.position.dx * size.width;
      final startY = node.position.dy * size.height;

      for (var targetId in node.connections) {
        final targetNode = nodeMap[targetId];
        if (targetNode != null) {
          final endX = targetNode.position.dx * size.width;
          final endY = targetNode.position.dy * size.height;
          canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
