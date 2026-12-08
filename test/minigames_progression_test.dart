import 'package:flutter_test/flutter_test.dart';

import 'package:chuchi/controllers/game_controller.dart';
import 'package:chuchi/models/game_state.dart';
import 'package:chuchi/services/storage_service.dart';

class _InMemoryStorageService extends StorageService {
  _InMemoryStorageService(this._stored);

  GameState _stored;

  @override
  Future<void> init() async {}

  @override
  GameState loadState() => _stored;

  @override
  Future<void> saveState(GameState state) async {
    _stored = state;
  }

  @override
  Future<void> clearState() async {
    _stored = GameState.initial();
  }
}

void main() {
  group('Playroom and Minigames', () {
    test('playWithBall increases fun, XP and coins while costing slight energy',
        () {
      final storage = _InMemoryStorageService(
        GameState.initial().copyWith(
          fun: 50,
          energy: 80,
          coins: 100,
          experience: 10,
        ),
      );
      final controller = GameController(
        storage: storage,
        enableLiveTicker: false,
      );

      final played = controller.playWithBall();

      expect(played, isTrue);
      expect(controller.state.fun, 57.0);
      expect(controller.state.energy, 78.0);
      expect(controller.state.coins, 101);
      expect(controller.state.experience, 16);
      controller.dispose();
    });

    test('completeMinigame awards coins, XP, fun and levels up if threshold met',
        () {
      final storage = _InMemoryStorageService(
        GameState.initial().copyWith(
          level: 1,
          experience: 85,
          coins: 50,
          fun: 40,
          energy: 70,
          isSleeping: true,
        ),
      );
      final controller = GameController(
        storage: storage,
        enableLiveTicker: false,
      );

      controller.completeMinigame(coinsEarned: 20, xpEarned: 25);

      expect(controller.state.isSleeping, isFalse);
      expect(controller.state.level, 2);
      expect(controller.state.experience, 10);
      // 50 iniciales + 20 ganadas + 45 bonus nivel 2 = 115
      expect(controller.state.coins, 115);
      expect(controller.state.fun, 54.0);
      expect(controller.state.energy, 64.0);
      controller.dispose();
    });
  });
}
