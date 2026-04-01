import 'dart:math';
import 'map_node.dart';

class MapGenerator {
  final Random _random = Random();

  List<MapNode> generateWorldMap(int worldLevel) {
    List<MapNode> nodes = [];

    // Simplistic linear branched map representation
    //   (Node 2)
    //  /        \
    // Start      Boss
    //  \        /
    //   (Node 3)

    nodes.add(
      MapNode(
        id: 'start',
        type: NodeType.start,
        connections: ['path_a_1', 'path_b_1'],
      ),
    );

    // Path A (Combat focus)
    nodes.add(
      MapNode(
        id: 'path_a_1',
        type: NodeType.combatSlime,
        connections: ['path_a_2'],
      ),
    );
    nodes.add(
      MapNode(id: 'path_a_2', type: NodeType.treasure, connections: ['boss']),
    );

    // Path B (Puzzle focus)
    nodes.add(
      MapNode(
        id: 'path_b_1',
        type: NodeType.puzzleBlock,
        connections: ['path_b_2'],
      ),
    );
    nodes.add(
      MapNode(
        id: 'path_b_2',
        type: NodeType.puzzleMatch3,
        connections: ['boss'],
      ),
    );

    // Boss node
    nodes.add(MapNode(id: 'boss', type: NodeType.combatBoss, connections: []));

    return nodes;
  }

  int rollDice() {
    return _random.nextInt(6) + 1;
  }
}
