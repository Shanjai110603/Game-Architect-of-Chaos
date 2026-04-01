import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../data/database_helper.dart';

class HeroRosterProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  // Maps hero name to their data
  Map<String, Map<String, dynamic>> heroes = {};

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  HeroRosterProvider() {
    loadHeroes();
  }

  Future<void> loadHeroes() async {
    _isLoading = true;
    notifyListeners();

    Database db = await _db.database;
    final List<Map<String, dynamic>> rawHeroes = await db.query('heroes');

    heroes.clear();
    for (var h in rawHeroes) {
      // Create a mutable copy
      heroes[h['name']] = Map<String, dynamic>.from(h);
    }

    _isLoading = false;
    notifyListeners();
  }

  bool isUnlocked(String name) {
    if (heroes.containsKey(name)) {
      return heroes[name]!['unlocked'] == 1;
    }
    return false;
  }

  int getLevel(String name) {
    if (heroes.containsKey(name)) {
      return heroes[name]!['level'] ?? 1;
    }
    return 1;
  }

  int getXP(String name) {
    if (heroes.containsKey(name)) {
      return heroes[name]!['xp'] ?? 0;
    }
    return 0;
  }

  Future<void> addXP(String name, int amount) async {
    if (!heroes.containsKey(name)) return;
    if (heroes[name]!['unlocked'] == 0) return;

    int currentXp = heroes[name]!['xp'];
    int currentLevel = heroes[name]!['level'];

    currentXp += amount;

    // Simplistic leveling math: level up every 100 * level XP
    int xpToNext = currentLevel * 100;
    while (currentXp >= xpToNext) {
      currentXp -= xpToNext;
      currentLevel++;
      xpToNext = currentLevel * 100;
    }

    heroes[name]!['xp'] = currentXp;
    heroes[name]!['level'] = currentLevel;

    Database db = await _db.database;
    await db.update(
      'heroes',
      {'xp': currentXp, 'level': currentLevel},
      where: 'name = ?',
      whereArgs: [name],
    );

    notifyListeners();
  }

  Future<void> unlockHero(String name) async {
    if (!heroes.containsKey(name)) return;

    heroes[name]!['unlocked'] = 1;

    Database db = await _db.database;
    await db.update(
      'heroes',
      {'unlocked': 1},
      where: 'name = ?',
      whereArgs: [name],
    );

    notifyListeners();
  }
}
