import 'package:flutter_test/flutter_test.dart';

import 'package:chuchi/models/clothing_item.dart';
import 'package:chuchi/models/game_state.dart';
import 'package:chuchi/models/room_type.dart';

void main() {
  group('GameState', () {
    test('serializes and deserializes preserving all fields', () {
      final original = GameState.initial().copyWith(
        hunger: 64.5,
        health: 88.0,
        fun: 72.0,
        energy: 50.0,
        cleanliness: 91.0,
        coins: 250,
        level: 3,
        experience: 140,
        isSleeping: true,
        christmasMode: false,
        currentRoom: RoomType.bedroom,
        ownedClothingIds: const ['hat_crown', 'glasses_cool'],
        equippedClothing: const {
          ClothingSlot.hat: 'hat_crown',
          ClothingSlot.glasses: 'glasses_cool',
        },
      );

      final restored = GameState.fromJson(original.toJson());

      expect(restored.hunger, 64.5);
      expect(restored.health, 88.0);
      expect(restored.fun, 72.0);
      expect(restored.energy, 50.0);
      expect(restored.cleanliness, 91.0);
      expect(restored.coins, 250);
      expect(restored.level, 3);
      expect(restored.experience, 140);
      expect(restored.isSleeping, isTrue);
      expect(restored.christmasMode, isFalse);
      expect(restored.currentRoom, RoomType.bedroom);
      expect(restored.ownedClothingIds, ['hat_crown', 'glasses_cool']);
      expect(restored.equippedClothing[ClothingSlot.hat], 'hat_crown');
      expect(restored.equippedClothing[ClothingSlot.glasses], 'glasses_cool');
    });

    test('clamps stat values between 0 and 100', () {
      final clamped = GameState.initial().copyWith(
        hunger: 140,
        health: -20,
        fun: 105,
        energy: -5,
      );

      expect(clamped.hunger, 100.0);
      expect(clamped.health, 0.0);
      expect(clamped.fun, 100.0);
      expect(clamped.energy, 0.0);
    });
  });
}
