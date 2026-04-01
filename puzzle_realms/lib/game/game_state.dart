import 'package:flutter/material.dart';

/// GDD-aligned GameState with combo, energy, level, world, and coin tracking.
class GameState extends ChangeNotifier {
  // ── Currency & XP ─────────────────────────────────────────────
  int _coins = 0;
  int get coins => _coins;

  int _experience = 0;
  int get experience => _experience;

  // ── Progress ──────────────────────────────────────────────────
  int _currentWorld = 1; // 1–5
  int _currentLevel = 1; // 1–30 per world
  int get currentWorld => _currentWorld;
  int get currentLevel => _currentLevel;

  // ── Puzzle Energy (GDD §9) ────────────────────────────────────
  int _energy = 0;
  static const int maxEnergy = 200; // GDD: "Energy Cap: 200 EP"
  int get energy => _energy;

  // ── Combo System (GDD §10) ────────────────────────────────────
  int _comboCount = 0;
  DateTime _lastComboTime = DateTime(0);
  static const Duration _comboWindow = Duration(milliseconds: 3000);

  int get comboCount => _comboCount;

  double get comboMultiplier {
    if (_comboCount >= 5) return 4.0;
    if (_comboCount >= 4) return 3.0;
    if (_comboCount >= 3) return 2.0;
    if (_comboCount >= 2) return 1.5;
    return 1.0;
  }

  String get comboLabel {
    if (_comboCount >= 5) return 'CHAOS BURST!';
    if (_comboCount >= 4) return 'COMBO x4';
    if (_comboCount >= 3) return 'COMBO x3';
    if (_comboCount >= 2) return 'COMBO x2';
    return '';
  }

  // Record a puzzle action and advance or reset combo chain
  void recordPuzzleAction() {
    final now = DateTime.now();
    if (now.difference(_lastComboTime) < _comboWindow) {
      _comboCount++;
    } else {
      _comboCount = 1;
    }
    _lastComboTime = now;
    notifyListeners();
  }

  // Reset combo (end of turn or timeout)
  void resetCombo() {
    _comboCount = 0;
    notifyListeners();
  }

  // ── Energy Management (GDD §9) ────────────────────────────────
  /// Add energy from a puzzle action. Applies combo multiplier.
  void addEnergy(int base) {
    recordPuzzleAction();
    final gained = (base * comboMultiplier).round();
    _energy = (_energy + gained).clamp(0, maxEnergy);
    notifyListeners();
  }

  /// Spend energy for a combat action. Returns true if successful.
  bool spendEnergy(int cost) {
    if (_energy < cost) return false;
    _energy -= cost;
    notifyListeners();
    return true;
  }

  // ── GDD Energy Awards (§9) ─────────────────────────────────────
  void onBlockRowClear(int rows) {
    // 1 row = 10 EP, Tetris (4 rows) = 50 EP
    if (rows >= 4) {
      addEnergy(50);
    } else {
      addEnergy(rows * 10);
    }
  }

  void onGemMatch(int count) {
    // Match 3 = 10, Match 4 = 20, Match 5 = 30
    if (count >= 5) {
      addEnergy(30);
    } else if (count >= 4) {
      addEnergy(20);
    } else {
      addEnergy(10);
    }
  }

  void onBubbleCluster(int count) {
    // Pop 3 = 10, Pop 5 = 20, Pop 10+ = 35
    if (count >= 10) {
      addEnergy(35);
    } else if (count >= 5) {
      addEnergy(20);
    } else {
      addEnergy(10);
    }
  }

  void onSudokuRow() => addEnergy(15);
  void onSudokuColumn() => addEnergy(15);
  void onSudokuZone() => addEnergy(25);
  void onSudokuBoard() => addEnergy(100);

  // ── Progress tracking ─────────────────────────────────────────
  void addCoins(int amount) {
    _coins += amount;
    notifyListeners();
  }

  void addExperience(int amount) {
    _experience += amount;
    notifyListeners();
  }

  void advanceLevel() {
    if (_currentLevel < 30) {
      _currentLevel++;
    } else if (_currentWorld < 5) {
      _currentWorld++;
      _currentLevel = 1;
    }
    notifyListeners();
  }
}
