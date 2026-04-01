// Defines the types of equipment available
enum EquipmentType { weapon, armor, accessory }

enum Rarity { common, rare, epic, legendary }

class Equipment {
  final String id;
  final String name;
  final EquipmentType type;
  final Rarity rarity;

  // Stat Boosts Minimum 1 active
  final int attackBonus;
  final int defenseBonus;
  final int hpBonus;

  String? equippedToHero;

  Equipment({
    required this.id,
    required this.name,
    required this.type,
    required this.rarity,
    this.attackBonus = 0,
    this.defenseBonus = 0,
    this.hpBonus = 0,
    this.equippedToHero,
  });

  // Convert from SQLite Map to Object
  factory Equipment.fromMap(Map<String, dynamic> map) {
    return Equipment(
      id: map['id'],
      name: map['name'],
      type: EquipmentType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
      ),
      rarity: Rarity.values.firstWhere(
        (e) => e.toString().split('.').last == map['rarity'],
      ),
      attackBonus: map['attack_bonus'] ?? 0,
      defenseBonus: map['defense_bonus'] ?? 0,
      hpBonus: map['hp_bonus'] ?? 0,
      equippedToHero: map['equipped_to'],
    );
  }

  // Convert Object to SQLite Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.toString().split('.').last,
      'rarity': rarity.toString().split('.').last,
      'attack_bonus': attackBonus,
      'defense_bonus': defenseBonus,
      'hp_bonus': hpBonus,
      'equipped_to': equippedToHero,
    };
  }
}
