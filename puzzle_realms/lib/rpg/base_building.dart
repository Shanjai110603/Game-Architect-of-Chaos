class BaseFacility {
  String name;
  int level;
  int upgradeCostCoins;

  BaseFacility({
    required this.name,
    this.level = 1,
    required this.upgradeCostCoins,
  });

  void upgrade() {
    level++;
    upgradeCostCoins = (upgradeCostCoins * 1.5).round();
  }
}

class BaseManager {
  late BaseFacility trainingHall;
  late BaseFacility puzzleLab;
  late BaseFacility treasureVault;

  BaseManager() {
    trainingHall = BaseFacility(name: 'Training Hall', upgradeCostCoins: 100);
    puzzleLab = BaseFacility(name: 'Puzzle Lab', upgradeCostCoins: 200);
    treasureVault = BaseFacility(name: 'Treasure Vault', upgradeCostCoins: 500);
  }

  bool canUpgrade(BaseFacility facility, int playerCoins) {
    return playerCoins >= facility.upgradeCostCoins;
  }
}
