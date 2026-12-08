import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/game_state.dart';

/// Servicio de persistencia local basado en Hive.
/// Guarda automáticamente el estado completo como JSON sin requerir generación de código.
class StorageService {
  static const String _boxName = 'chuchi_storage';
  static const String _stateKey = 'game_state_v1';

  Box<String>? _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
  }

  GameState loadState() {
    final raw = _box?.get(_stateKey);
    if (raw == null || raw.isEmpty) {
      return GameState.initial();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return GameState.fromJson(decoded);
      }
      if (decoded is Map) {
        return GameState.fromJson(
          decoded.map((k, v) => MapEntry(k.toString(), v)),
        );
      }
    } catch (_) {
      // Si el guardado estuviera corrupto, se restaura una partida inicial segura.
    }
    return GameState.initial();
  }

  Future<void> saveState(GameState state) async {
    final box = _box;
    if (box == null) return;
    final payload = state.copyWith(lastSavedAt: DateTime.now()).toJson();
    await box.put(_stateKey, jsonEncode(payload));
  }

  Future<void> clearState() async {
    await _box?.delete(_stateKey);
  }
}
