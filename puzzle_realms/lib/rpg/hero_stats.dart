class HeroStats {
  int level;
  int experience;
  int attack;
  int baseAttack;
  int maxHp;
  int baseMaxHp;

  HeroStats({
    this.level = 1,
    this.experience = 0,
    this.baseAttack = 10,
    this.baseMaxHp = 100,
  }) : attack = baseAttack,
       maxHp = baseMaxHp;

  int experienceToNextLevel() {
    return level * 100; // Linear scaling for example
  }

  void addExperience(int xp) {
    experience += xp;
    while (experience >= experienceToNextLevel()) {
      experience -= experienceToNextLevel();
      levelUp();
    }
  }

  void levelUp() {
    level++;
    baseAttack += 5;
    baseMaxHp += 20;
    _recalculateStats();
  }

  void _recalculateStats() {
    attack = baseAttack;
    maxHp = baseMaxHp;
  }
}
