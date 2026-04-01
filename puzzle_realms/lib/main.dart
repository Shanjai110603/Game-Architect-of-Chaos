import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'game/game_state.dart';
import 'state/player_state_provider.dart';
import 'state/hero_roster_provider.dart';
import 'state/inventory_provider.dart';
import 'ui/main_menu.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // TODO: Initialize ads here
  runApp(const PuzzleRealmsApp());
}

class PuzzleRealmsApp extends StatelessWidget {
  const PuzzleRealmsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameState()),
        ChangeNotifierProvider(create: (_) => PlayerStateProvider()),
        ChangeNotifierProvider(create: (_) => HeroRosterProvider()),
        ChangeNotifierProvider(create: (_) => InventoryProvider()),
      ],
      child: MaterialApp(
        title: 'Puzzle Realms: Architects of Chaos',
        theme: ThemeData.dark(),
        home: const MainMenuScreen(),
      ),
    );
  }
}
