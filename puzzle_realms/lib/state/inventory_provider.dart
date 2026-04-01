import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../rpg/equipment.dart';

class InventoryProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  List<Equipment> _inventory = [];
  List<Equipment> get inventory => _inventory;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  InventoryProvider() {
    loadInventory();
  }

  Future<void> loadInventory() async {
    _isLoading = true;
    notifyListeners();

    final db = await _db.database;
    final rawItems = await db.query('inventory');

    _inventory = rawItems.map((map) => Equipment.fromMap(map)).toList();

    _isLoading = false;
    notifyListeners();
  }

  List<Equipment> getEquipmentForHero(String heroName) {
    return _inventory.where((item) => item.equippedToHero == heroName).toList();
  }

  List<Equipment> getUnequippedItems() {
    return _inventory.where((item) => item.equippedToHero == null).toList();
  }

  Future<void> addEquipment(Equipment item) async {
    final db = await _db.database;
    await db.insert('inventory', item.toMap());
    _inventory.add(item);
    notifyListeners();
  }

  Future<void> equipItem(String heroName, Equipment itemToEquip) async {
    // 1. Unequip any existing item of the same type for this hero
    final currentEquipped = getEquipmentForHero(
      heroName,
    ).where((e) => e.type == itemToEquip.type).toList();

    for (var existing in currentEquipped) {
      existing.equippedToHero = null;
      await _updateInDb(existing);
    }

    // 2. Equip new item
    itemToEquip.equippedToHero = heroName;
    await _updateInDb(itemToEquip);

    notifyListeners();
  }

  Future<void> unequipItem(Equipment item) async {
    item.equippedToHero = null;
    await _updateInDb(item);
    notifyListeners();
  }

  Future<void> _updateInDb(Equipment item) async {
    final db = await _db.database;
    await db.update(
      'inventory',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }
}
