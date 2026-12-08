import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../../controllers/game_controller.dart';
import '../../models/chuchi_mood.dart';
import '../../widgets/chuchi/chuchi_character.dart';
import '../../widgets/minigames/minigame_result_dialog.dart';

enum _DropKind { apple, strawberry, cake, coin, hazard }

class _FallingDrop {
  _FallingDrop({
    required this.x,
    required this.y,
    required this.speed,
    required this.kind,
  });

  double x;
  double y;
  final double speed;
  final _DropKind kind;
}

/// Minijuego 1: Atrapa comida que cae del cielo y evita objetos malos.
class FoodDropGame extends StatefulWidget {
  const FoodDropGame({super.key});

  @override
  State<FoodDropGame> createState() => _FoodDropGameState();
}

class _FoodDropGameState extends State<FoodDropGame>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final Random _random = Random();
  final List<_FallingDrop> _drops = [];

  Duration _lastElapsed = Duration.zero;
  double _spawnTimer = 0.0;
  double _playerX = 0.5;
  int _score = 0;
  int _bonusCoins = 0;
  int _lives = 3;
  bool _isGameOver = false;
  bool _isEatingFlash = false;
  double _eatingFlashTimer = 0.0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _resetGame() {
    setState(() {
      _drops.clear();
      _lastElapsed = Duration.zero;
      _spawnTimer = 0.0;
      _playerX = 0.5;
      _score = 0;
      _bonusCoins = 0;
      _lives = 3;
      _isGameOver = false;
      _isEatingFlash = false;
      _eatingFlashTimer = 0.0;
    });
    if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    if (_isGameOver) return;
    final rawDt = _lastElapsed == Duration.zero
        ? 0.016
        : (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    final dt = rawDt.clamp(0.0, 0.05);

    _spawnTimer += dt;
    final spawnInterval = max(0.38, 0.95 - (_score / 600.0));
    if (_spawnTimer >= spawnInterval) {
      _spawnTimer = 0.0;
      _spawnDrop();
    }

    if (_isEatingFlash) {
      _eatingFlashTimer -= dt;
      if (_eatingFlashTimer <= 0) {
        _isEatingFlash = false;
      }
    }

    final difficultyBoost = 1.0 + (_score / 500.0);
    final toRemove = <_FallingDrop>[];

    for (final drop in _drops) {
      drop.y += drop.speed * difficultyBoost * dt;

      // Colisión con Chuchi en la zona inferior.
      final caughtY = drop.y >= 0.76 && drop.y <= 0.90;
      final caughtX = (drop.x - _playerX).abs() <= 0.115;
      if (caughtY && caughtX) {
        toRemove.add(drop);
        _handleCatch(drop);
        if (_isGameOver) break;
      } else if (drop.y > 1.06) {
        toRemove.add(drop);
      }
    }

    _drops.removeWhere(toRemove.contains);
    if (mounted) {
      setState(() {});
    }
  }

  void _spawnDrop() {
    final roll = _random.nextDouble();
    final _DropKind kind;
    if (roll < 0.24) {
      kind = _DropKind.hazard;
    } else if (roll < 0.36) {
      kind = _DropKind.coin;
    } else if (roll < 0.58) {
      kind = _DropKind.apple;
    } else if (roll < 0.80) {
      kind = _DropKind.strawberry;
    } else {
      kind = _DropKind.cake;
    }

    _drops.add(
      _FallingDrop(
        x: 0.08 + _random.nextDouble() * 0.84,
        y: -0.05,
        speed: 0.28 + _random.nextDouble() * 0.16,
        kind: kind,
      ),
    );
  }

  void _handleCatch(_FallingDrop drop) {
    switch (drop.kind) {
      case _DropKind.apple:
      case _DropKind.strawberry:
      case _DropKind.cake:
        _score += 10;
        _isEatingFlash = true;
        _eatingFlashTimer = 0.28;
      case _DropKind.coin:
        _score += 15;
        _bonusCoins += 3;
      case _DropKind.hazard:
        _lives -= 1;
        if (_lives <= 0) {
          _finishGame();
        }
    }
  }

  Future<void> _finishGame() async {
    _isGameOver = true;
    _ticker.stop();

    final coinsEarned = max(2, (_score ~/ 15) + _bonusCoins);
    final xpEarned = max(6, _score ~/ 8);
    context.read<GameController>().completeMinigame(
          coinsEarned: coinsEarned,
          xpEarned: xpEarned,
        );

    final playAgain = await showMinigameResultDialog(
      context,
      title: '¡Fin de Atrapa Comida!',
      score: _score,
      coinsEarned: coinsEarned,
      xpEarned: xpEarned,
    );

    if (!mounted) return;
    if (playAgain == true) {
      _resetGame();
    } else {
      Navigator.of(context).pop();
    }
  }

  Widget _buildDropIcon(_DropKind kind) {
    return switch (kind) {
      _DropKind.apple => const Icon(
          Icons.eco_rounded,
          color: Color(0xFFE53935),
          size: 34,
        ),
      _DropKind.strawberry => const Icon(
          Icons.favorite_rounded,
          color: Color(0xFFEC407A),
          size: 32,
        ),
      _DropKind.cake => const Icon(
          Icons.cake_rounded,
          color: Color(0xFFF06292),
          size: 34,
        ),
      _DropKind.coin => const Icon(
          Icons.monetization_on_rounded,
          color: Color(0xFFFFC107),
          size: 34,
        ),
      _DropKind.hazard => const Icon(
          Icons.dangerous_rounded,
          color: Color(0xFF37474F),
          size: 34,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE1F5FE), Color(0xFFFFF3E0)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (details) {
                  setState(() {
                    _playerX = (_playerX + details.delta.dx / width)
                        .clamp(0.08, 0.92);
                  });
                },
                onTapDown: (details) {
                  setState(() {
                    _playerX =
                        (details.localPosition.dx / width).clamp(0.08, 0.92);
                  });
                },
                child: Stack(
                  children: [
                    // Elementos cayendo
                    for (final drop in _drops)
                      Positioned(
                        left: drop.x * width - 18,
                        top: drop.y * height - 18,
                        child: _buildDropIcon(drop.kind),
                      ),

                    // Suelo decorativo de tulipanes
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        height: 62,
                        color: const Color(0x6681C784),
                      ),
                    ),

                    // Chuchi jugador
                    Positioned(
                      left: _playerX * width - 48,
                      top: height * 0.77,
                      child: ChuchiCharacter(
                        mood: _isEatingFlash
                            ? ChuchiMood.eating
                            : ChuchiMood.happy,
                        equippedItems: controller.equippedItems,
                        size: 96,
                      ),
                    ),

                    // Barra superior del minijuego
                    Positioned(
                      top: 8,
                      left: 12,
                      right: 12,
                      child: Row(
                        children: [
                          IconButton.filledTonal(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                          const SizedBox(width: 8),
                          _HudChip(text: 'Puntos: $_score'),
                          const Spacer(),
                          Row(
                            children: List.generate(3, (index) {
                              return Icon(
                                index < _lives
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: Colors.redAccent,
                                size: 22,
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HudChip extends StatelessWidget {
  const _HudChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: Color(0xFF4E342E),
        ),
      ),
    );
  }
}
