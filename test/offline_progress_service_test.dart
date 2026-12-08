import 'package:flutter_test/flutter_test.dart';

import 'package:chuchi/models/game_state.dart';
import 'package:chuchi/services/offline_progress_service.dart';
import 'package:chuchi/services/progression_service.dart';

void main() {
  group('OfflineProgressService', () {
    test('reduces bars proportionally when Chuchi was awake', () {
      final t0 = DateTime(2026, 12, 7, 10, 0);
      final t1 = t0.add(const Duration(hours: 4));

      final initial = GameState.initial().copyWith(
        hunger: 80,
        health: 95,
        fun: 80,
        energy: 80,
        cleanliness: 90,
        isSleeping: false,
        lastSavedAt: t0,
      );

      final report = OfflineProgressService.applyElapsedTime(initial, now: t1);

      expect(report.hasNoticeableChange, isTrue);
      expect(report.nextState.hunger, closeTo(54.0, 0.01));
      expect(report.nextState.fun, closeTo(58.0, 0.01));
      expect(report.nextState.energy, closeTo(62.0, 0.01));
      expect(report.nextState.cleanliness, closeTo(74.0, 0.01));
      expect(report.nextState.health, 95.0);
    });

    test('recovers energy when Chuchi was left sleeping', () {
      final t0 = DateTime(2026, 12, 7, 10, 0);
      final t1 = t0.add(const Duration(hours: 3));

      final initial = GameState.initial().copyWith(
        hunger: 80,
        health: 80,
        fun: 70,
        energy: 25,
        cleanliness: 80,
        isSleeping: true,
        lastSavedAt: t0,
      );

      final report = OfflineProgressService.applyElapsedTime(initial, now: t1);

      expect(report.wasSleeping, isTrue);
      expect(report.nextState.energy, closeTo(79.0, 0.01));
      expect(report.energyDelta, greaterThan(0));
      expect(report.nextState.health, greaterThan(80.0));
    });

    test('reduces health when hunger and cleanliness become critical', () {
      final t0 = DateTime(2026, 12, 7, 10, 0);
      final t1 = t0.add(const Duration(hours: 10));

      final initial = GameState.initial().copyWith(
        hunger: 15,
        cleanliness: 20,
        health: 90,
        isSleeping: false,
        lastSavedAt: t0,
      );

      final report = OfflineProgressService.applyElapsedTime(initial, now: t1);

      expect(report.nextState.hunger, 0.0);
      expect(report.nextState.cleanliness, 0.0);
      expect(report.nextState.health, lessThan(90.0));
    });
  });

  group('ProgressionService', () {
    test('levels up and awards bonus coins when XP threshold is reached', () {
      final state = GameState.initial().copyWith(
        level: 1,
        experience: 90,
        coins: 100,
      );

      final result = ProgressionService.addExperienceAndCoins(
        state,
        xpGained: 25,
        coinsGained: 5,
      );

      expect(result.didLevelUp, isTrue);
      expect(result.levelsGained, 1);
      expect(result.nextState.level, 2);
      expect(result.nextState.experience, 15);
      // Nivel 2 da 25 + (2 * 10) = 45 monedas de bonus + 5 ganadas.
      expect(result.bonusCoins, 45);
      expect(result.nextState.coins, 150);
    });
  });
}
