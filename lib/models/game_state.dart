import 'clothing_item.dart';
import 'room_type.dart';

/// Estado persistente completo de la partida de Chuchi.
class GameState {
  const GameState({
    required this.hunger,
    required this.health,
    required this.fun,
    required this.energy,
    required this.cleanliness,
    required this.coins,
    required this.level,
    required this.experience,
    required this.isSleeping,
    this.christmasMode = true,
    required this.currentRoom,
    required this.foodInventory,
    required this.potionInventory,
    required this.ownedClothingIds,
    required this.equippedClothing,
    required this.lastSavedAt,
  });

  factory GameState.initial() {
    return GameState(
      hunger: 85.0,
      health: 95.0,
      fun: 80.0,
      energy: 90.0,
      cleanliness: 95.0,
      coins: 150,
      level: 1,
      experience: 0,
      isSleeping: false,
      christmasMode: true,
      currentRoom: RoomType.kitchen,
      foodInventory: const {
        'apple': 3,
        'strawberry': 2,
        'milk': 1,
        'gingerbread': 1,
        'candy_cane': 1,
      },
      potionInventory: const {
        'health_potion': 1,
        'energy_potion': 1,
        'hunger_potion': 1,
      },
      ownedClothingIds: const [],
      equippedClothing: const {},
      lastSavedAt: DateTime.now(),
    );
  }

  final double hunger;
  final double health;
  final double fun;
  final double energy;
  final double cleanliness;
  final int coins;
  final int level;
  final int experience;
  final bool isSleeping;
  final bool christmasMode;
  final RoomType currentRoom;
  final Map<String, int> foodInventory;
  final Map<String, int> potionInventory;
  final List<String> ownedClothingIds;
  final Map<ClothingSlot, String?> equippedClothing;
  final DateTime lastSavedAt;

  int get experienceToNextLevel => level * 100;

  GameState copyWith({
    double? hunger,
    double? health,
    double? fun,
    double? energy,
    double? cleanliness,
    int? coins,
    int? level,
    int? experience,
    bool? isSleeping,
    bool? christmasMode,
    RoomType? currentRoom,
    Map<String, int>? foodInventory,
    Map<String, int>? potionInventory,
    List<String>? ownedClothingIds,
    Map<ClothingSlot, String?>? equippedClothing,
    DateTime? lastSavedAt,
  }) {
    return GameState(
      hunger: (hunger ?? this.hunger).clamp(0.0, 100.0),
      health: (health ?? this.health).clamp(0.0, 100.0),
      fun: (fun ?? this.fun).clamp(0.0, 100.0),
      energy: (energy ?? this.energy).clamp(0.0, 100.0),
      cleanliness: (cleanliness ?? this.cleanliness).clamp(0.0, 100.0),
      coins: (coins ?? this.coins) < 0 ? 0 : (coins ?? this.coins),
      level: (level ?? this.level) < 1 ? 1 : (level ?? this.level),
      experience: (experience ?? this.experience) < 0
          ? 0
          : (experience ?? this.experience),
      isSleeping: isSleeping ?? this.isSleeping,
      christmasMode: christmasMode ?? this.christmasMode,
      currentRoom: currentRoom ?? this.currentRoom,
      foodInventory: foodInventory ?? this.foodInventory,
      potionInventory: potionInventory ?? this.potionInventory,
      ownedClothingIds: ownedClothingIds ?? this.ownedClothingIds,
      equippedClothing: equippedClothing ?? this.equippedClothing,
      lastSavedAt: lastSavedAt ?? this.lastSavedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hunger': hunger,
      'health': health,
      'fun': fun,
      'energy': energy,
      'cleanliness': cleanliness,
      'coins': coins,
      'level': level,
      'experience': experience,
      'isSleeping': isSleeping,
      'christmasMode': christmasMode,
      'currentRoom': currentRoom.name,
      'foodInventory': foodInventory,
      'potionInventory': potionInventory,
      'ownedClothingIds': ownedClothingIds,
      'equippedClothing': {
        for (final entry in equippedClothing.entries) entry.key.name: entry.value,
      },
      'lastSavedAt': lastSavedAt.toIso8601String(),
    };
  }

  factory GameState.fromJson(Map<String, dynamic> json) {
    final defaults = GameState.initial();

    final rawFood = json['foodInventory'];
    final foodInventory = <String, int>{};
    if (rawFood is Map) {
      for (final entry in rawFood.entries) {
        final count = (entry.value as num?)?.toInt();
        if (count != null && count > 0) {
          foodInventory[entry.key.toString()] = count;
        }
      }
    }

    final rawPotions = json['potionInventory'];
    final potionInventory = <String, int>{};
    if (rawPotions is Map) {
      for (final entry in rawPotions.entries) {
        final count = (entry.value as num?)?.toInt();
        if (count != null && count > 0) {
          potionInventory[entry.key.toString()] = count;
        }
      }
    }

    final rawOwned = json['ownedClothingIds'];
    final ownedClothingIds = rawOwned is List
        ? rawOwned.map((e) => e.toString()).toList()
        : defaults.ownedClothingIds;

    final rawEquipped = json['equippedClothing'];
    final equippedClothing = <ClothingSlot, String?>{};
    if (rawEquipped is Map) {
      for (final entry in rawEquipped.entries) {
        final slot = ClothingSlot.fromName(entry.key.toString());
        if (slot != null && entry.value != null) {
          equippedClothing[slot] = entry.value.toString();
        }
      }
    }

    final parsedDate = DateTime.tryParse(json['lastSavedAt']?.toString() ?? '');

    return GameState(
      hunger: ((json['hunger'] as num?)?.toDouble() ?? defaults.hunger)
          .clamp(0.0, 100.0),
      health: ((json['health'] as num?)?.toDouble() ?? defaults.health)
          .clamp(0.0, 100.0),
      fun: ((json['fun'] as num?)?.toDouble() ?? defaults.fun)
          .clamp(0.0, 100.0),
      energy: ((json['energy'] as num?)?.toDouble() ?? defaults.energy)
          .clamp(0.0, 100.0),
      cleanliness:
          ((json['cleanliness'] as num?)?.toDouble() ?? defaults.cleanliness)
              .clamp(0.0, 100.0),
      coins: (json['coins'] as num?)?.toInt() ?? defaults.coins,
      level: (json['level'] as num?)?.toInt() ?? defaults.level,
      experience: (json['experience'] as num?)?.toInt() ?? defaults.experience,
      isSleeping: json['isSleeping'] as bool? ?? defaults.isSleeping,
      christmasMode: json['christmasMode'] as bool? ?? defaults.christmasMode,
      currentRoom: RoomType.fromName(json['currentRoom']?.toString()),
      foodInventory:
          rawFood is Map ? foodInventory : defaults.foodInventory,
      potionInventory:
          rawPotions is Map ? potionInventory : defaults.potionInventory,
      ownedClothingIds: ownedClothingIds,
      equippedClothing: equippedClothing,
      lastSavedAt: parsedDate ?? defaults.lastSavedAt,
    );
  }
}
