import '../models/game_state.dart';

/// Resultado de otorgar experiencia y posibles subidas de nivel.
class ProgressionResult {
  const ProgressionResult({
    required this.nextState,
    required this.levelsGained,
    required this.bonusCoins,
  });

  final GameState nextState;
  final int levelsGained;
  final int bonusCoins;

  bool get didLevelUp => levelsGained > 0;
}

/// Gestiona la experiencia, subida de niveles y recompensas de monedas.
abstract final class ProgressionService {
  static ProgressionResult addExperienceAndCoins(
    GameState state, {
    int xpGained = 0,
    int coinsGained = 0,
  }) {
    var level = state.level;
    var xp = state.experience + xpGained;
    var coins = state.coins + coinsGained;
    var levelsGained = 0;
    var bonusCoins = 0;

    while (xp >= level * 100) {
      xp -= level * 100;
      level += 1;
      levelsGained += 1;
      final levelReward = 25 + (level * 10);
      bonusCoins += levelReward;
      coins += levelReward;
    }

    return ProgressionResult(
      nextState: state.copyWith(
        level: level,
        experience: xp,
        coins: coins,
      ),
      levelsGained: levelsGained,
      bonusCoins: bonusCoins,
    );
  }
}
