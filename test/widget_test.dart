import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:chuchi/controllers/game_controller.dart';
import 'package:chuchi/models/game_state.dart';
import 'package:chuchi/screens/game_screen.dart';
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
  testWidgets('GameScreen renders HUD, room title and quick actions',
      (tester) async {
    final storage = _InMemoryStorageService(GameState.initial());
    final controller = GameController(
      storage: storage,
      enableLiveTicker: false,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<GameController>.value(
        value: controller,
        child: const MaterialApp(
          home: GameScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Cocina'), findsOneWidget);
    expect(find.text('Tienda'), findsOneWidget);
    expect(find.text('Armario'), findsOneWidget);

    controller.dispose();
  });
}
