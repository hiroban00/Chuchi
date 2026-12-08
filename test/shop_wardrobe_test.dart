import 'package:flutter_test/flutter_test.dart';

import 'package:chuchi/controllers/game_controller.dart';
import 'package:chuchi/models/clothing_item.dart';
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
  group('Shop and Wardrobe', () {
    test('buyFood and buyPotion deduct coins and increment inventory', () {
      final storage = _InMemoryStorageService(
        GameState.initial().copyWith(coins: 100),
      );
      final controller = GameController(
        storage: storage,
        enableLiveTicker: false,
      );

      expect(controller.buyFood('burger'), isTrue);
      expect(controller.state.coins, 75);
      expect(controller.state.foodInventory['burger'], 1);

      expect(controller.buyPotion('max_potion'), isTrue);
      expect(controller.state.coins, 10);
      expect(controller.state.potionInventory['max_potion'], 1);

      // Ya no alcanza para otra poción de 65 monedas.
      expect(controller.buyPotion('max_potion'), isFalse);
      controller.dispose();
    });

    test('buyClothing auto-equips and handles shirt vs suit exclusivity', () {
      final storage = _InMemoryStorageService(
        GameState.initial().copyWith(coins: 300),
      );
      final controller = GameController(
        storage: storage,
        enableLiveTicker: false,
      );

      expect(controller.buyClothing('shirt_hoodie'), isTrue);
      expect(controller.equippedItems[ClothingSlot.shirt]?.id, 'shirt_hoodie');

      // Equipar un traje completo reemplaza la camiseta.
      expect(controller.buyClothing('suit_pajamas'), isTrue);
      expect(controller.equippedItems[ClothingSlot.suit]?.id, 'suit_pajamas');
      expect(controller.equippedItems[ClothingSlot.shirt], isNull);

      // Volver a equipar la camiseta desde el armario quita el traje.
      expect(controller.toggleEquipClothing('shirt_hoodie'), isTrue);
      expect(controller.equippedItems[ClothingSlot.shirt]?.id, 'shirt_hoodie');
      expect(controller.equippedItems[ClothingSlot.suit], isNull);

      // Quitar camiseta deja ambas ranuras vacías.
      expect(controller.toggleEquipClothing('shirt_hoodie'), isFalse);
      expect(controller.equippedItems[ClothingSlot.shirt], isNull);

      controller.dispose();
    });
  });
}
