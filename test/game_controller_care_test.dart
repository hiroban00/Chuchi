import 'package:flutter_test/flutter_test.dart';

import 'package:chuchi/controllers/game_controller.dart';
import 'package:chuchi/models/chuchi_mood.dart';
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
  group('GameController care interactions', () {
    test('feedFood consumes inventory, restores hunger and gains XP/coins', () {
      final storage = _InMemoryStorageService(
        GameState.initial().copyWith(
          hunger: 50,
          coins: 100,
          foodInventory: const {'apple': 2},
        ),
      );
      final controller = GameController(
        storage: storage,
        enableLiveTicker: false,
      );

      final fed = controller.feedFood('apple');

      expect(fed, isTrue);
      expect(controller.state.hunger, 66.0);
      expect(controller.state.foodInventory['apple'], 1);
      expect(controller.state.coins, 102);
      expect(controller.currentMood, ChuchiMood.eating);
      controller.dispose();
    });

    test('rinseWithShower cleans Chuchi to 100%', () {
      final storage = _InMemoryStorageService(
        GameState.initial().copyWith(cleanliness: 25),
      );
      final controller = GameController(
        storage: storage,
        enableLiveTicker: false,
      );

      expect(controller.currentMood, ChuchiMood.dirty);

      controller.rinseWithShower();

      expect(controller.state.cleanliness, 100.0);
      expect(controller.currentMood, ChuchiMood.happy);
      controller.dispose();
    });

    test('usePotion consumes potion and restores target stat', () {
      final storage = _InMemoryStorageService(
        GameState.initial().copyWith(
          health: 20,
          potionInventory: const {'health_potion': 1},
        ),
      );
      final controller = GameController(
        storage: storage,
        enableLiveTicker: false,
      );

      expect(controller.currentMood, ChuchiMood.sick);

      final used = controller.usePotion('health_potion');

      expect(used, isTrue);
      expect(controller.state.health, 75.0);
      expect(controller.state.potionInventory.containsKey('health_potion'),
          isFalse);
      controller.dispose();
    });

    test('toggleSleep switches mood to sleeping', () {
      final storage = _InMemoryStorageService(GameState.initial());
      final controller = GameController(
        storage: storage,
        enableLiveTicker: false,
      );

      expect(controller.state.isSleeping, isFalse);
      controller.toggleSleep();
      expect(controller.state.isSleeping, isTrue);
      expect(controller.currentMood, ChuchiMood.sleeping);

      controller.dispose();
    });
  });
}
