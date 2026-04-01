import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/inventory_provider.dart';
import '../state/hero_roster_provider.dart';
import '../rpg/equipment.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _selectedHero = 'Knight';

  @override
  Widget build(BuildContext context) {
    final inventoryState = context.watch<InventoryProvider>();
    final heroState = context.watch<HeroRosterProvider>();

    if (inventoryState.isLoading || heroState.isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF13111C),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final unlockedHeroes = heroState.heroes.keys
        .where((h) => heroState.isUnlocked(h))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF13111C),
      appBar: AppBar(
        title: const Text(
          'Armory',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.blueAccent,
          ),
        ),
        backgroundColor: const Color(0xFF0D0A1A),
      ),
      body: Row(
        children: [
          // Left Side: Inventory Stash
          Expanded(
            flex: 1,
            child: Container(
              color: const Color(0xFF1A1A2E),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'STASH',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const Divider(color: Colors.blueAccent),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 1,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                      itemCount: inventoryState.getUnequippedItems().length,
                      itemBuilder: (ctx, idx) {
                        final item = inventoryState.getUnequippedItems()[idx];
                        return Draggable<Equipment>(
                          data: item,
                          feedback: Material(
                            color: Colors.transparent,
                            child: _buildItemIcon(item, size: 80),
                          ),
                          childWhenDragging: Opacity(
                            opacity: 0.3,
                            child: _buildItemCard(item),
                          ),
                          child: _buildItemCard(item),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Right Side: Hero Equipment Slots
          Expanded(
            flex: 2,
            child: Column(
              children: [
                // Hero Selector
                Container(
                  color: const Color(0xFF0D0A1A),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: unlockedHeroes.map((hName) {
                        final isSelected = hName == _selectedHero;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedHero = hName),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.blueAccent
                                  : Colors.transparent,
                              border: Border.all(color: Colors.blueAccent),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              hName,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.blueAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                // Hero Stats & Slots
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Equipment Slots
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildEquipmentSlot(
                              context,
                              inventoryState,
                              EquipmentType.weapon,
                            ),
                            const SizedBox(height: 24),
                            _buildEquipmentSlot(
                              context,
                              inventoryState,
                              EquipmentType.armor,
                            ),
                            const SizedBox(height: 24),
                            _buildEquipmentSlot(
                              context,
                              inventoryState,
                              EquipmentType.accessory,
                            ),
                          ],
                        ),

                        // Hero Visual & Base Stats Summary
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.person,
                              size: 100,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _selectedHero,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Level ${heroState.getLevel(_selectedHero)}',
                              style: const TextStyle(color: Colors.greenAccent),
                            ),
                            const SizedBox(height: 16),
                            _buildStatReadout(
                              'ATTACK',
                              _calculateStatTotal(inventoryState, 'attack'),
                            ),
                            _buildStatReadout(
                              'DEFENSE',
                              _calculateStatTotal(inventoryState, 'defense'),
                            ),
                            _buildStatReadout(
                              'HP',
                              _calculateStatTotal(inventoryState, 'hp'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _calculateStatTotal(InventoryProvider inv, String statType) {
    int total = 0;
    final equipped = inv.getEquipmentForHero(_selectedHero);
    for (var item in equipped) {
      if (statType == 'attack') total += item.attackBonus;
      if (statType == 'defense') total += item.defenseBonus;
      if (statType == 'hp') total += item.hpBonus;
    }
    return total;
  }

  Widget _buildStatReadout(String label, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(color: Colors.grey, fontSize: 16),
          ),
          Text(
            '+$value',
            style: const TextStyle(
              color: Colors.blueAccent,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquipmentSlot(
    BuildContext context,
    InventoryProvider inv,
    EquipmentType slotType,
  ) {
    final equippedItems = inv.getEquipmentForHero(_selectedHero);
    final currentItem = equippedItems.cast<Equipment?>().firstWhere(
      (e) => e?.type == slotType,
      orElse: () => null,
    );

    return DragTarget<Equipment>(
      onWillAcceptWithDetails: (details) => details.data.type == slotType,
      onAcceptWithDetails: (details) {
        inv.equipItem(_selectedHero, details.data);
      },
      builder: (context, candidateData, rejectedData) {
        bool isHovering = candidateData.isNotEmpty;

        return GestureDetector(
          onTap: () {
            if (currentItem != null) {
              inv.unequipItem(currentItem);
            }
          },
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isHovering
                  ? Colors.blueAccent.withOpacity(0.3)
                  : const Color(0xFF2A2440),
              border: Border.all(
                color: isHovering ? Colors.white : Colors.blueAccent,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: currentItem == null
                ? Center(
                    child: Icon(
                      slotType == EquipmentType.weapon
                          ? Icons.colorize
                          : slotType == EquipmentType.armor
                          ? Icons.shield
                          : Icons.ring_volume,
                      color: Colors.grey.withOpacity(0.5),
                      size: 40,
                    ),
                  )
                : _buildItemCard(currentItem),
          ),
        );
      },
    );
  }

  Widget _buildItemCard(Equipment item) {
    Color rarityColor = Colors.grey;
    if (item.rarity == Rarity.rare) rarityColor = Colors.blue;
    if (item.rarity == Rarity.epic) rarityColor = Colors.purple;
    if (item.rarity == Rarity.legendary) rarityColor = Colors.orange;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        border: Border.all(color: rarityColor, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(child: _buildItemIcon(item, size: 40)),
    );
  }

  Widget _buildItemIcon(Equipment item, {double size = 40}) {
    IconData icon = Icons.help;
    if (item.type == EquipmentType.weapon) icon = Icons.colorize;
    if (item.type == EquipmentType.armor) icon = Icons.shield;
    if (item.type == EquipmentType.accessory) icon = Icons.ring_volume;

    Color rarityColor = Colors.grey;
    if (item.rarity == Rarity.rare) rarityColor = Colors.blue;
    if (item.rarity == Rarity.epic) rarityColor = Colors.purple;
    if (item.rarity == Rarity.legendary) rarityColor = Colors.orange;

    return Icon(icon, color: rarityColor, size: size);
  }
}
