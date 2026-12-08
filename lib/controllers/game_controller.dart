import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/item_catalog.dart';
import '../models/chuchi_mood.dart';
import '../models/clothing_item.dart';
import '../models/game_state.dart';
import '../models/room_type.dart';
import '../services/offline_progress_service.dart';
import '../services/progression_service.dart';
import '../services/storage_service.dart';

/// Evento emitido cuando Chuchi sube de nivel.
class LevelUpNotification {
  const LevelUpNotification({
    required this.newLevel,
    required this.bonusCoins,
  });

  final int newLevel;
  final int bonusCoins;
}

/// Controlador principal del estado de Chuchi con tiempo offline, cuidados y autoguardado.
class GameController extends ChangeNotifier {
  GameController({
    required StorageService storage,
    GameState? initialState,
    bool enableLiveTicker = true,
  }) : _storage = storage {
    final loaded = initialState ?? storage.loadState();
    final report = OfflineProgressService.applyElapsedTime(loaded);
    _state = report.nextState;
    if (report.hasNoticeableChange) {
      _pendingOfflineReport = report;
    }
    unawaited(_storage.saveState(_state));

    if (enableLiveTicker) {
      _liveTicker = Timer.periodic(
        const Duration(seconds: 4),
        (_) => _tickLiveProgress(),
      );
    }
  }

  final StorageService _storage;
  late GameState _state;
  Timer? _liveTicker;
  Timer? _eatingResetTimer;
  bool _isEating = false;
  DateTime? _lastPetRewardAt;

  OfflineReport? _pendingOfflineReport;
  LevelUpNotification? _pendingLevelUp;

  GameState get state => _state;
  RoomType get currentRoom => _state.currentRoom;
  int get currentRoomIndex => RoomType.values.indexOf(_state.currentRoom);
  OfflineReport? get pendingOfflineReport => _pendingOfflineReport;
  LevelUpNotification? get pendingLevelUp => _pendingLevelUp;

  ChuchiMood get currentMood {
    if (_state.isSleeping) return ChuchiMood.sleeping;
    if (_isEating) return ChuchiMood.eating;
    if (_state.health < 35) return ChuchiMood.sick;
    if (_state.cleanliness < 40) return ChuchiMood.dirty;
    if (_state.hunger < 35) return ChuchiMood.hungry;
    return ChuchiMood.happy;
  }

  /// Resuelve las prendas actualmente equipadas para renderizar en el Stack de Chuchi.
  Map<ClothingSlot, ClothingItem> get equippedItems {
    final result = <ClothingSlot, ClothingItem>{};
    for (final entry in _state.equippedClothing.entries) {
      final id = entry.value;
      if (id == null) continue;
      final item = ItemCatalog.findClothing(id);
      if (item != null) {
        result[entry.key] = item;
      }
    }
    return result;
  }

  /// Compra comida para la nevera descontando monedas.
  bool buyFood(String foodId) {
    final food = ItemCatalog.findFood(foodId);
    if (food == null || _state.coins < food.price) return false;

    final nextFood = Map<String, int>.from(_state.foodInventory);
    nextFood[foodId] = (nextFood[foodId] ?? 0) + 1;

    _commitState(
      _state.copyWith(
        coins: _state.coins - food.price,
        foodInventory: nextFood,
      ),
    );
    return true;
  }

  /// Compra una poción para el laboratorio descontando monedas.
  bool buyPotion(String potionId) {
    final potion = ItemCatalog.findPotion(potionId);
    if (potion == null || _state.coins < potion.price) return false;

    final nextPotions = Map<String, int>.from(_state.potionInventory);
    nextPotions[potionId] = (nextPotions[potionId] ?? 0) + 1;

    _commitState(
      _state.copyWith(
        coins: _state.coins - potion.price,
        potionInventory: nextPotions,
      ),
    );
    return true;
  }

  /// Compra una prenda de ropa si aún no se posee y alcanza el saldo; la equipa al instante.
  bool buyClothing(String clothingId) {
    final item = ItemCatalog.findClothing(clothingId);
    if (item == null) return false;
    if (_state.ownedClothingIds.contains(clothingId)) return false;
    if (_state.coins < item.price) return false;

    final nextOwned = List<String>.from(_state.ownedClothingIds)..add(clothingId);
    final nextEquipped = _equipIntoMap(_state.equippedClothing, item);

    _commitState(
      _state.copyWith(
        coins: _state.coins - item.price,
        ownedClothingIds: nextOwned,
        equippedClothing: nextEquipped,
      ),
    );
    return true;
  }

  /// Equipa o quita una prenda ya comprada desde el armario.
  bool toggleEquipClothing(String clothingId) {
    if (!_state.ownedClothingIds.contains(clothingId)) return false;
    final item = ItemCatalog.findClothing(clothingId);
    if (item == null) return false;

    final nextEquipped = Map<ClothingSlot, String?>.from(_state.equippedClothing);
    if (nextEquipped[item.slot] == item.id) {
      nextEquipped.remove(item.slot);
      _commitState(_state.copyWith(equippedClothing: nextEquipped));
      return false;
    }

    _commitState(
      _state.copyWith(
        equippedClothing: _equipIntoMap(nextEquipped, item),
      ),
    );
    return true;
  }

  void unequipAllClothing() {
    if (_state.equippedClothing.isEmpty) return;
    _commitState(_state.copyWith(equippedClothing: const {}));
  }

  Map<ClothingSlot, String?> _equipIntoMap(
    Map<ClothingSlot, String?> source,
    ClothingItem item,
  ) {
    final next = Map<ClothingSlot, String?>.from(source);
    if (item.slot == ClothingSlot.suit) {
      next.remove(ClothingSlot.shirt);
    } else if (item.slot == ClothingSlot.shirt) {
      next.remove(ClothingSlot.suit);
    }
    next[item.slot] = item.id;
    return next;
  }

  void dismissOfflineReport() {
    if (_pendingOfflineReport == null) return;
    _pendingOfflineReport = null;
    notifyListeners();
  }

  void dismissLevelUp() {
    if (_pendingLevelUp == null) return;
    _pendingLevelUp = null;
    notifyListeners();
  }

  void goToRoom(RoomType room) {
    if (room == _state.currentRoom) return;
    _commitState(_state.copyWith(currentRoom: room));
  }

  void goToRoomIndex(int index) {
    final rooms = RoomType.values;
    final safeIndex = ((index % rooms.length) + rooms.length) % rooms.length;
    goToRoom(rooms[safeIndex]);
  }

  void nextRoom() {
    goToRoomIndex(currentRoomIndex + 1);
  }

  void previousRoom() {
    goToRoomIndex(currentRoomIndex - 1);
  }

  void setTemporaryEating(bool eating) {
    if (_isEating == eating) return;
    _isEating = eating;
    notifyListeners();
  }

  /// Acaricia a Chuchi. Devuelve true si recibió recompensa de experiencia/diversión.
  bool petChuchi() {
    if (_state.isSleeping) return false;

    final now = DateTime.now();
    final canReward = _lastPetRewardAt == null ||
        now.difference(_lastPetRewardAt!) >= const Duration(seconds: 3);

    if (!canReward) return false;

    _lastPetRewardAt = now;
    applyCareAction(
      funDelta: 4.0,
      xpGained: 4,
      coinsGained: 1,
    );
    return true;
  }

  /// Alimenta a Chuchi con un alimento del inventario.
  bool feedFood(String foodId) {
    if (_state.isSleeping) return false;
    final currentQty = _state.foodInventory[foodId] ?? 0;
    final food = ItemCatalog.findFood(foodId);
    if (currentQty <= 0 || food == null) return false;

    final nextFood = Map<String, int>.from(_state.foodInventory);
    if (currentQty <= 1) {
      nextFood.remove(foodId);
    } else {
      nextFood[foodId] = currentQty - 1;
    }

    _eatingResetTimer?.cancel();
    _isEating = true;
    _eatingResetTimer = Timer(const Duration(milliseconds: 1100), () {
      _isEating = false;
      notifyListeners();
    });

    final updatedStats = _state.copyWith(
      hunger: _state.hunger + food.hungerRestore,
      health: _state.health + food.healthDelta,
      fun: _state.fun + food.funDelta,
      energy: _state.energy + food.energyDelta,
      foodInventory: nextFood,
    );

    _applyProgressionAndCommit(
      updatedStats,
      xpGained: food.xpGain,
      coinsGained: 2,
    );
    return true;
  }

  /// Limpia parcialmente a Chuchi al pasar el jabón.
  void scrubWithSoap({double cleanlinessGain = 8.0}) {
    if (_state.isSleeping) return;
    final hadDirt = _state.cleanliness < 98;
    applyCareAction(
      cleanlinessDelta: cleanlinessGain,
      xpGained: hadDirt ? 2 : 0,
    );
  }

  /// Enjuaga a Chuchi con la ducha, dejándolo reluciente.
  bool rinseWithShower() {
    if (_state.isSleeping) return false;
    final neededWash = _state.cleanliness < 90;
    applyCareAction(
      cleanlinessDelta: 100.0,
      funDelta: 3.0,
      xpGained: neededWash ? 10 : 2,
      coinsGained: neededWash ? 4 : 0,
    );
    return true;
  }

  /// Administra una poción del inventario del laboratorio.
  bool usePotion(String potionId) {
    final currentQty = _state.potionInventory[potionId] ?? 0;
    final potion = ItemCatalog.findPotion(potionId);
    if (currentQty <= 0 || potion == null) return false;

    final nextPotions = Map<String, int>.from(_state.potionInventory);
    if (currentQty <= 1) {
      nextPotions.remove(potionId);
    } else {
      nextPotions[potionId] = currentQty - 1;
    }

    final updatedStats = _state.copyWith(
      health: _state.health + potion.healthRestore,
      energy: _state.energy + potion.energyRestore,
      hunger: _state.hunger + potion.hungerRestore,
      fun: _state.fun + potion.funRestore,
      cleanliness: _state.cleanliness + potion.cleanlinessRestore,
      potionInventory: nextPotions,
    );

    _applyProgressionAndCommit(
      updatedStats,
      xpGained: potion.xpGain,
      coinsGained: 2,
    );
    return true;
  }

  /// Enciende o apaga la lámpara del dormitorio para que Chuchi duerma.
  void toggleSleep() {
    _commitState(_state.copyWith(isSleeping: !_state.isSleeping));
  }

  /// Activa o desactiva la ambientación navideña en las habitaciones.
  void toggleChristmasMode() {
    _commitState(_state.copyWith(christmasMode: !_state.christmasMode));
  }

  /// Interacción con la pelota en la Sala de Juegos.
  bool playWithBall() {
    if (_state.isSleeping) return false;
    applyCareAction(
      funDelta: 7.0,
      energyDelta: -2.0,
      xpGained: 6,
      coinsGained: 1,
    );
    return true;
  }

  /// Registra el resultado de un minijuego y otorga monedas, diversión y XP.
  void completeMinigame({
    required int coinsEarned,
    required int xpEarned,
    double funGain = 14.0,
    double energyCost = 6.0,
  }) {
    applyCareAction(
      funDelta: funGain,
      energyDelta: -energyCost,
      xpGained: xpEarned,
      coinsGained: coinsEarned,
      isSleeping: false,
    );
  }

  /// Aplica cambios a las barras de Chuchi, otorga XP/monedas y verifica subida de nivel.
  void applyCareAction({
    double hungerDelta = 0,
    double healthDelta = 0,
    double funDelta = 0,
    double energyDelta = 0,
    double cleanlinessDelta = 0,
    int xpGained = 0,
    int coinsGained = 0,
    bool? isSleeping,
  }) {
    final updatedStats = _state.copyWith(
      hunger: _state.hunger + hungerDelta,
      health: _state.health + healthDelta,
      fun: _state.fun + funDelta,
      energy: _state.energy + energyDelta,
      cleanliness: _state.cleanliness + cleanlinessDelta,
      isSleeping: isSleeping,
    );

    _applyProgressionAndCommit(
      updatedStats,
      xpGained: xpGained,
      coinsGained: coinsGained,
    );
  }

  void _applyProgressionAndCommit(
    GameState updatedStats, {
    int xpGained = 0,
    int coinsGained = 0,
  }) {
    final progression = ProgressionService.addExperienceAndCoins(
      updatedStats,
      xpGained: xpGained,
      coinsGained: coinsGained,
    );

    if (progression.didLevelUp) {
      _pendingLevelUp = LevelUpNotification(
        newLevel: progression.nextState.level,
        bonusCoins: progression.bonusCoins,
      );
    }

    _commitState(progression.nextState);
  }

  /// Sincroniza el paso del tiempo al volver del segundo plano.
  void syncOnResume() {
    final report = OfflineProgressService.applyElapsedTime(_state);
    _state = report.nextState;
    if (report.hasNoticeableChange) {
      _pendingOfflineReport = report;
    }
    notifyListeners();
    unawaited(_storage.saveState(_state));
  }

  void _tickLiveProgress() {
    // Mientras duerme dentro de la app, recupera energía de forma visible.
    if (_state.isSleeping) {
      final refreshed = _state.copyWith(
        energy: _state.energy + 1.5,
        lastSavedAt: DateTime.now(),
      );
      _state = refreshed;
      notifyListeners();
      unawaited(_storage.saveState(_state));
      return;
    }

    final report = OfflineProgressService.applyElapsedTime(_state);
    _state = report.nextState;
    notifyListeners();
    unawaited(_storage.saveState(_state));
  }

  Future<void> saveNow() async {
    _state = _state.copyWith(lastSavedAt: DateTime.now());
    await _storage.saveState(_state);
  }

  Future<void> resetProgress() async {
    await _storage.clearState();
    _pendingOfflineReport = null;
    _pendingLevelUp = null;
    _state = GameState.initial();
    notifyListeners();
    await saveNow();
  }

  void _commitState(GameState nextState) {
    _state = nextState.copyWith(lastSavedAt: DateTime.now());
    notifyListeners();
    unawaited(_storage.saveState(_state));
  }

  @override
  void dispose() {
    _liveTicker?.cancel();
    _eatingResetTimer?.cancel();
    super.dispose();
  }
}
