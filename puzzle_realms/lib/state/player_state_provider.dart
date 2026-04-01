import 'package:flutter/material.dart';
import '../data/database_helper.dart';

class PlayerStateProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  int coins = 0;
  int crystals = 0;
  int currentWorld = 1;
  int currentNode = 1;

  // Building Levels
  int trainingHallLevel = 1;
  int treasureVaultLevel = 1;
  int observatoryLevel = 1;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  PlayerStateProvider() {
    loadState();
  }

  Future<void> loadState() async {
    _isLoading = true;
    notifyListeners();

    // 1. Load Player State
    final stateData = await _db.getPlayerState();
    if (stateData != null) {
      coins = stateData['coins'] ?? 0;
      crystals = stateData['crystals'] ?? 0;
      currentWorld = stateData['current_world'] ?? 1;
      currentNode = stateData['current_node'] ?? 1;
    }

    // 2. Load Buildings
    final buildings = await _db.getBaseBuildings();
    for (var b in buildings) {
      if (b['name'] == 'Training Hall') trainingHallLevel = b['level'];
      if (b['name'] == 'Treasure Vault') treasureVaultLevel = b['level'];
      if (b['name'] == 'Observatory') observatoryLevel = b['level'];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addCoins(int amount) async {
    coins += amount;
    await _saveState();
  }

  Future<bool> spendCoins(int amount) async {
    if (coins >= amount) {
      coins -= amount;
      await _saveState();
      return true;
    }
    return false;
  }

  Future<void> addCrystals(int amount) async {
    crystals += amount;
    await _saveState();
  }

  Future<bool> spendCrystals(int amount) async {
    if (crystals >= amount) {
      crystals -= amount;
      await _saveState();
      return true;
    }
    return false;
  }

  Future<void> upgradeBuilding(String name) async {
    int nextLevel = 2;
    if (name == 'Training Hall') nextLevel = trainingHallLevel + 1;
    if (name == 'Treasure Vault') nextLevel = treasureVaultLevel + 1;
    if (name == 'Observatory') nextLevel = observatoryLevel + 1;

    await _db.updateBuildingLevel(name, nextLevel);
    await loadState(); // reload to sync memory
  }

  Future<void> _saveState() async {
    final state = {
      'coins': coins,
      'crystals': crystals,
      'current_world': currentWorld,
      'current_node': currentNode,
    };
    await _db.updatePlayerState(state);
    notifyListeners();
  }
}
