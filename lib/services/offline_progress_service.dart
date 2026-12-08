import '../models/game_state.dart';

/// Resultado legible tras aplicar el paso del tiempo offline.
class OfflineReport {
  const OfflineReport({
    required this.nextState,
    required this.elapsed,
    required this.wasSleeping,
    required this.hungerDelta,
    required this.healthDelta,
    required this.funDelta,
    required this.energyDelta,
    required this.cleanlinessDelta,
  });

  final GameState nextState;
  final Duration elapsed;
  final bool wasSleeping;
  final double hungerDelta;
  final double healthDelta;
  final double funDelta;
  final double energyDelta;
  final double cleanlinessDelta;

  bool get hasNoticeableChange => elapsed.inMinutes >= 5;
}

/// Calcula el cambio proporcional de necesidades según las horas transcurridas.
abstract final class OfflineProgressService {
  // Tasas por hora despierto (diseñadas para ritmo amigable estilo Pou).
  static const double _hungerLossPerHourAwake = 6.5;
  static const double _funLossPerHourAwake = 5.5;
  static const double _energyLossPerHourAwake = 4.5;
  static const double _cleanlinessLossPerHourAwake = 4.0;

  // Tasas por hora dormido.
  static const double _energyGainPerHourSleeping = 18.0;
  static const double _hungerLossPerHourSleeping = 3.0;
  static const double _funLossPerHourSleeping = 1.5;
  static const double _cleanlinessLossPerHourSleeping = 1.5;

  // Tope máximo de simulación offline (72 horas) para no castigar en exceso.
  static const double _maxSimulatedHours = 72.0;

  static OfflineReport applyElapsedTime(
    GameState state, {
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();
    final rawElapsed = currentTime.difference(state.lastSavedAt);

    if (rawElapsed <= Duration.zero) {
      return OfflineReport(
        nextState: state.copyWith(lastSavedAt: currentTime),
        elapsed: Duration.zero,
        wasSleeping: state.isSleeping,
        hungerDelta: 0,
        healthDelta: 0,
        funDelta: 0,
        energyDelta: 0,
        cleanlinessDelta: 0,
      );
    }

    final double hours =
        (rawElapsed.inSeconds / 3600.0).clamp(0.0, _maxSimulatedHours);

    final double nextHunger;
    final double nextFun;
    final double nextEnergy;
    final double nextCleanliness;

    if (state.isSleeping) {
      nextHunger =
          (state.hunger - hours * _hungerLossPerHourSleeping).clamp(0.0, 100.0);
      nextFun = (state.fun - hours * _funLossPerHourSleeping).clamp(0.0, 100.0);
      nextEnergy =
          (state.energy + hours * _energyGainPerHourSleeping).clamp(0.0, 100.0);
      nextCleanliness =
          (state.cleanliness - hours * _cleanlinessLossPerHourSleeping)
              .clamp(0.0, 100.0);
    } else {
      nextHunger =
          (state.hunger - hours * _hungerLossPerHourAwake).clamp(0.0, 100.0);
      nextFun = (state.fun - hours * _funLossPerHourAwake).clamp(0.0, 100.0);
      nextEnergy =
          (state.energy - hours * _energyLossPerHourAwake).clamp(0.0, 100.0);
      nextCleanliness =
          (state.cleanliness - hours * _cleanlinessLossPerHourAwake)
              .clamp(0.0, 100.0);
    }

    // La salud baja si pasa tiempo con hambre severa o mucha suciedad,
    // y se recupera levemente mientras duerme bien alimentado y limpio.
    double healthChange = 0.0;
    if (nextHunger < 20.0) {
      healthChange -= hours * 3.5;
    }
    if (nextCleanliness < 25.0) {
      healthChange -= hours * 2.5;
    }
    if (state.isSleeping && nextHunger >= 35.0 && nextCleanliness >= 35.0) {
      healthChange += hours * 2.5;
    }
    final nextHealth = (state.health + healthChange).clamp(0.0, 100.0);

    final nextState = state.copyWith(
      hunger: nextHunger,
      health: nextHealth,
      fun: nextFun,
      energy: nextEnergy,
      cleanliness: nextCleanliness,
      lastSavedAt: currentTime,
    );

    return OfflineReport(
      nextState: nextState,
      elapsed: rawElapsed,
      wasSleeping: state.isSleeping,
      hungerDelta: nextState.hunger - state.hunger,
      healthDelta: nextState.health - state.health,
      funDelta: nextState.fun - state.fun,
      energyDelta: nextState.energy - state.energy,
      cleanlinessDelta: nextState.cleanliness - state.cleanliness,
    );
  }
}
