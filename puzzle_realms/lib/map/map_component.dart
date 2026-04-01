import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'map_node.dart';

class MapNodeComponent extends PositionComponent {
  final MapNode node;

  MapNodeComponent({required this.node}) {
    size = Vector2(50, 50);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final paint = Paint()..color = _getColorForNodeType(node.type);
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), 20, paint);

    // Draw icon or text placeholder
    final textPainter = TextPainter(
      text: TextSpan(
        text: node.id.substring(0, 1).toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.x - textPainter.width) / 2,
        (size.y - textPainter.height) / 2,
      ),
    );
  }

  Color _getColorForNodeType(NodeType type) {
    switch (type) {
      case NodeType.start:
        return Colors.green;
      case NodeType.combatSlime:
        return Colors.redAccent;
      case NodeType.combatOrc:
        return Colors.red;
      case NodeType.combatBoss:
        return Colors.purple;
      case NodeType.treasure:
        return Colors.amber;
      case NodeType.puzzleBlock:
      case NodeType.puzzleMatch3:
        return Colors.blue;
      case NodeType.safeCamp:
        return Colors.teal;
    }
  }
}
