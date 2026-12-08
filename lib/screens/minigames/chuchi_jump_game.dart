import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../../controllers/game_controller.dart';
import '../../models/chuchi_mood.dart';
import '../../widgets/chuchi/chuchi_character.dart';
import '../../widgets/minigames/minigame_result_dialog.dart';

enum _PlatformKind { normal, bouncy, moving }

class _JumpPlatform {
  _JumpPlatform({
    required this.x,
    required this.y,
    required this.width,
    required this.kind,
    this.vx = 0,
  });

  double x;
  double y;
  final double width;
  final _PlatformKind kind;
  double vx;
}

class _JumpCoin {
  _JumpCoin({required this.x, required this.y});

  double x;
  double y;
}

/// Minijuego 2: Salto infinito hacia arriba sobre plataformas de tulipanes.
class ChuchiJumpGame extends StatefulWidget {
  const ChuchiJumpGame({super.key});

  @override
  State<ChuchiJumpGame> createState() => _ChuchiJumpGameState();
}

class _ChuchiJumpGameState extends State<ChuchiJumpGame>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final Random _random = Random();

  final List<_JumpPlatform> _platforms = [];
  final List<_JumpCoin> _coins = [];

  bool _initialized = false;
  double _width = 360;
  double _height = 680;
  double _playerX = 180;
  double _playerY = 480;
  double _vy = -650;
  double _moveInput = 0; // -1 izq, 0 quieto, 1 der

  Duration _lastElapsed = Duration.zero;
  int _score = 0;
  int _collectedCoins = 0;
  bool _isGameOver = false;

  static const double _gravity = 1320.0;
  static const double _jumpVelocity = -720.0;
  static const double _bouncyVelocity = -1040.0;
  static const double _playerSize = 78.0;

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

  void _initWorld(double width, double height) {
    _width = width;
    _height = height;
    _platforms.clear();
    _coins.clear();

    _playerX = width * 0.5;
    _playerY = height * 0.74;
    _vy = _jumpVelocity;
    _score = 0;
    _collectedCoins = 0;
    _isGameOver = false;
    _lastElapsed = Duration.zero;

    // Plataforma segura inicial justo debajo de Chuchi.
    _platforms.add(
      _JumpPlatform(
        x: width * 0.5 - 55,
        y: height * 0.84,
        width: 110,
        kind: _PlatformKind.normal,
      ),
    );

    var y = height * 0.72;
    while (y > -80) {
      _spawnPlatformAt(y);
      y -= 86 + _random.nextDouble() * 26;
    }

    _initialized = true;
  }

  void _spawnPlatformAt(double y) {
    final platWidth = 84.0;
    final x = 16.0 + _random.nextDouble() * max(20.0, _width - platWidth - 32);
    final roll = _random.nextDouble();
    final _PlatformKind kind;
    var vx = 0.0;

    if (roll < 0.18) {
      kind = _PlatformKind.bouncy;
    } else if (roll < 0.36 && _score > 60) {
      kind = _PlatformKind.moving;
      vx = (_random.nextBool() ? 1 : -1) * (80 + _random.nextDouble() * 60);
    } else {
      kind = _PlatformKind.normal;
    }

    _platforms.add(
      _JumpPlatform(x: x, y: y, width: platWidth, kind: kind, vx: vx),
    );

    if (_random.nextDouble() < 0.38) {
      _coins.add(_JumpCoin(x: x + platWidth * 0.5, y: y - 28));
    }
  }

  void _onTick(Duration elapsed) {
    if (!_initialized || _isGameOver) return;

    final rawDt = _lastElapsed == Duration.zero
        ? 0.016
        : (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    final dt = rawDt.clamp(0.0, 0.05);

    // Movimiento horizontal por toque lateral o arrastre.
    if (_moveInput != 0) {
      _playerX += _moveInput * 320 * dt;
    }
    if (_playerX < -20) {
      _playerX = _width + 20;
    } else if (_playerX > _width + 20) {
      _playerX = -20;
    }

    // Plataformas móviles.
    for (final p in _platforms) {
      if (p.kind == _PlatformKind.moving) {
        p.x += p.vx * dt;
        if (p.x <= 8 || p.x + p.width >= _width - 8) {
          p.vx = -p.vx;
          p.x = p.x.clamp(8.0, _width - p.width - 8.0);
        }
      }
    }

    // Física vertical.
    final previousFeetY = _playerY + _playerSize * 0.45;
    _vy += _gravity * dt;
    _playerY += _vy * dt;
    final currentFeetY = _playerY + _playerSize * 0.45;

    // Rebote al caer sobre plataformas.
    if (_vy > 0) {
      for (final p in _platforms) {
        final withinX =
            _playerX >= p.x - 18 && _playerX <= p.x + p.width + 18;
        final crossedTop = previousFeetY <= p.y + 8 && currentFeetY >= p.y;
        if (withinX && crossedTop) {
          _playerY = p.y - _playerSize * 0.45;
          _vy = p.kind == _PlatformKind.bouncy
              ? _bouncyVelocity
              : _jumpVelocity;
          break;
        }
      }
    }

    // Recolección de monedas flotantes.
    _coins.removeWhere((coin) {
      final dx = coin.x - _playerX;
      final dy = coin.y - _playerY;
      if (dx * dx + dy * dy < 42 * 42) {
        _collectedCoins += 2;
        _score += 20;
        return true;
      }
      return false;
    });

    // Desplazamiento de cámara hacia arriba.
    final cameraThreshold = _height * 0.42;
    if (_playerY < cameraThreshold) {
      final shift = cameraThreshold - _playerY;
      _playerY = cameraThreshold;
      _score += (shift * 0.25).round();

      for (final p in _platforms) {
        p.y += shift;
      }
      for (final c in _coins) {
        c.y += shift;
      }

      _platforms.removeWhere((p) => p.y > _height + 40);
      _coins.removeWhere((c) => c.y > _height + 40);

      var topMostY = _platforms.isEmpty
          ? _height
          : _platforms.map((p) => p.y).reduce(min);
      while (topMostY > -40) {
        topMostY -= 86 + _random.nextDouble() * 24;
        _spawnPlatformAt(topMostY);
      }
    }

    // Caída al vacío.
    if (_playerY > _height + 65) {
      _finishGame();
      return;
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _finishGame() async {
    _isGameOver = true;
    _ticker.stop();

    final coinsEarned = max(2, (_score ~/ 25) + _collectedCoins);
    final xpEarned = max(6, _score ~/ 12);
    context.read<GameController>().completeMinigame(
          coinsEarned: coinsEarned,
          xpEarned: xpEarned,
        );

    final playAgain = await showMinigameResultDialog(
      context,
      title: '¡Fin de Chuchi Jump!',
      score: _score,
      coinsEarned: coinsEarned,
      xpEarned: xpEarned,
    );

    if (!mounted) return;
    if (playAgain == true) {
      setState(() {
        _initWorld(_width, _height);
      });
      _ticker.start();
    } else {
      Navigator.of(context).pop();
    }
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
            colors: [Color(0xFFE8EAF6), Color(0xFFFCE4EC)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (!_initialized) {
                _initWorld(constraints.maxWidth, constraints.maxHeight);
              }

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (details) {
                  setState(() {
                    _playerX += details.delta.dx;
                  });
                },
                onTapDown: (details) {
                  _moveInput =
                      details.localPosition.dx < _width * 0.5 ? -1 : 1;
                },
                onTapUp: (_) => _moveInput = 0,
                onTapCancel: () => _moveInput = 0,
                child: Stack(
                  children: [
                    // Plataformas
                    for (final p in _platforms)
                      Positioned(
                        left: p.x,
                        top: p.y,
                        child: Container(
                          width: p.width,
                          height: 16,
                          decoration: BoxDecoration(
                            color: switch (p.kind) {
                              _PlatformKind.normal => const Color(0xFF66BB6A),
                              _PlatformKind.bouncy => const Color(0xFFF06292),
                              _PlatformKind.moving => const Color(0xFF42A5F5),
                            },
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),

                    // Monedas
                    for (final c in _coins)
                      Positioned(
                        left: c.x - 13,
                        top: c.y - 13,
                        child: const Icon(
                          Icons.monetization_on_rounded,
                          color: Color(0xFFFFC107),
                          size: 26,
                        ),
                      ),

                    // Chuchi saltando
                    if (_initialized)
                      Positioned(
                        left: _playerX - _playerSize * 0.5,
                        top: _playerY - _playerSize * 0.5,
                        child: ChuchiCharacter(
                          mood: ChuchiMood.happy,
                          equippedItems: controller.equippedItems,
                          size: _playerSize,
                        ),
                      ),

                    // HUD superior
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
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              'Altura: $_score · +$_collectedCoins',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4E342E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Positioned(
                      bottom: 10,
                      left: 0,
                      right: 0,
                      child: Text(
                        'Arrastra o toca izquierda/derecha para moverte',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0x884E342E),
                        ),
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
