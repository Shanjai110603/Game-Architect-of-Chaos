import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Sound Effects'),
            value: true,
            onChanged: (val) {},
          ),
          SwitchListTile(
            title: const Text('Music'),
            value: true,
            onChanged: (val) {},
          ),
        ],
      ),
    );
  }
}
