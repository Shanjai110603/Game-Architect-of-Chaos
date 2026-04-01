import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/player_state_provider.dart';

class BaseScreen extends StatelessWidget {
  const BaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF13111C),
      appBar: AppBar(
        title: const Text(
          'Strategist Headquarters',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber),
        ),
        backgroundColor: const Color(0xFF0D0A1A),
        elevation: 4,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Consumer<PlayerStateProvider>(
              builder: (context, state, child) {
                return Row(
                  children: [
                    const Icon(
                      Icons.monetization_on,
                      color: Colors.yellow,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${state.coins}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      body: Consumer<PlayerStateProvider>(
        builder: (context, state, child) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildFacilityCard(
                context,
                state,
                'Training Hall',
                'Increases Hero XP gains in combat.',
                Icons.fitness_center,
                state.trainingHallLevel,
              ),
              const SizedBox(height: 16),
              _buildFacilityCard(
                context,
                state,
                'Treasure Vault',
                'Improves rarity chance for dropped equipment.',
                Icons.account_balance,
                state.treasureVaultLevel,
              ),
              const SizedBox(height: 16),
              _buildFacilityCard(
                context,
                state,
                'Observatory',
                'Better dice rolls on the Strategy Board.',
                Icons.biotech,
                state.observatoryLevel,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFacilityCard(
    BuildContext context,
    PlayerStateProvider state,
    String name,
    String desc,
    IconData icon,
    int currentLevel,
  ) {
    int upgradeCost = currentLevel * 500;
    bool canAfford = state.coins >= upgradeCost;

    return Card(
      color: const Color(0xFF2A2440),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A2E),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.amber, width: 2),
              ),
              child: Icon(icon, color: Colors.amber, size: 36),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Level $currentLevel',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.greenAccent,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canAfford
                        ? Colors.green.shade700
                        : Colors.grey.shade800,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: canAfford
                      ? () async {
                          bool success = await state.spendCoins(upgradeCost);
                          if (success) {
                            await state.upgradeBuilding(name);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '$name upgraded to Level ${currentLevel + 1}!',
                                  style: const TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.purple,
                              ),
                            );
                          }
                        }
                      : null,
                  child: const Text('RESTORE'),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.monetization_on,
                      color: canAfford ? Colors.yellow : Colors.grey,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$upgradeCost',
                      style: TextStyle(
                        fontSize: 12,
                        color: canAfford ? Colors.yellow : Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
