import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'puzzle_realms.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    // Player State
    await db.execute('''
      CREATE TABLE player_state (
        id INTEGER PRIMARY KEY,
        coins INTEGER DEFAULT 0,
        crystals INTEGER DEFAULT 0,
        current_world INTEGER DEFAULT 1,
        current_node INTEGER DEFAULT 1
      )
    ''');

    // Base Buildings
    await db.execute('''
      CREATE TABLE base_buildings (
        name TEXT PRIMARY KEY,
        level INTEGER DEFAULT 1
      )
    ''');

    // Inventory
    await db.execute('''
      CREATE TABLE inventory (
        id TEXT PRIMARY KEY,
        name TEXT,
        type TEXT,
        attack_bonus INTEGER,
        defense_bonus INTEGER,
        hp_bonus INTEGER,
        rarity TEXT,
        equipped_to TEXT
      )
    ''');

    // Hero Roster
    await db.execute('''
      CREATE TABLE heroes (
        name TEXT PRIMARY KEY,
        level INTEGER DEFAULT 1,
        xp INTEGER DEFAULT 0,
        unlocked INTEGER DEFAULT 0
      )
    ''');

    // Default Seed Data
    await db.insert('player_state', {
      'id': 1,
      'coins': 500,
      'crystals': 50,
      'current_world': 1,
      'current_node': 1,
    });

    // Default Base Buildings
    await db.insert('base_buildings', {'name': 'Training Hall', 'level': 1});
    await db.insert('base_buildings', {'name': 'Treasure Vault', 'level': 1});
    await db.insert('base_buildings', {'name': 'Observatory', 'level': 1});

    // Default Starting Heroes (Knight and Mage unlocked, others locked)
    await db.insert('heroes', {
      'name': 'Knight',
      'level': 1,
      'xp': 0,
      'unlocked': 1,
    });
    await db.insert('heroes', {
      'name': 'Mage',
      'level': 1,
      'xp': 0,
      'unlocked': 1,
    });
    await db.insert('heroes', {
      'name': 'Archer',
      'level': 1,
      'xp': 0,
      'unlocked': 0,
    });
    await db.insert('heroes', {
      'name': 'Tank',
      'level': 1,
      'xp': 0,
      'unlocked': 0,
    });
  }

  // --- Player State Methods ---
  Future<Map<String, dynamic>?> getPlayerState() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'player_state',
      where: 'id = ?',
      whereArgs: [1],
    );
    if (maps.isNotEmpty) return maps.first;
    return null;
  }

  Future<int> updatePlayerState(Map<String, dynamic> state) async {
    Database db = await database;
    return await db.update(
      'player_state',
      state,
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  // --- Base Buildings Methods ---
  Future<List<Map<String, dynamic>>> getBaseBuildings() async {
    Database db = await database;
    return await db.query('base_buildings');
  }

  Future<int> updateBuildingLevel(String name, int newLevel) async {
    Database db = await database;
    return await db.update(
      'base_buildings',
      {'level': newLevel},
      where: 'name = ?',
      whereArgs: [name],
    );
  }
}
