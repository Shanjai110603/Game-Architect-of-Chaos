enum NodeType {
  start,
  combatSlime,
  combatOrc,
  combatBoss,
  treasure,
  puzzleBlock,
  puzzleMatch3,
  safeCamp,
}

class MapNode {
  final String id;
  final NodeType type;
  final List<String> connections; // IDs of connected nodes

  MapNode({required this.id, required this.type, required this.connections});
}
