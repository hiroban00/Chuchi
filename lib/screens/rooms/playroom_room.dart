import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../../controllers/game_controller.dart';
import '../../models/room_type.dart';
import '../../widgets/common/item_sprite_badge.dart';
import '../minigames/chuchi_jump_game.dart';
import '../minigames/food_drop_game.dart';
import '../minigames/tulip_memory_game.dart';
import 'room_view.dart';

class PlayroomRoom extends StatefulWidget {
  const PlayroomRoom({super.key});

  @override
  State<PlayroomRoom> createState() => _PlayroomRoomState();
}

class _PlayroomRoomState extends State<PlayroomRoom>
    with SingleTickerProviderStateMixin {
  late final Ticker _ballTicker;
  final Random _random = Random();

  // Posición y velocidad normalizadas de la pelota dentro de la habitación.
  double _ballX = 0.72;
  double _ballY = 0.68;
  double _vx = 0.0;
  double _vy = 0.0;
  Duration _lastElapsed = Duration.zero;
  DateTime? _lastRewardAt;

  @override
  void initState() {
    super.initState();
    _ballTicker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ballTicker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final rawDt = _lastElapsed == Duration.zero
        ? 0.016
        : (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    final dt = rawDt.clamp(0.0, 0.05);

    if (_vx.abs() < 0.005 && _vy.abs() < 0.005 && _ballY >= 0.71) {
      return;
    }

    _vy += 1.65 * dt; // Gravedad suave
    _ballX += _vx * dt;
    _ballY += _vy * dt;

    if (_ballX < 0.14) {
      _ballX = 0.14;
      _vx = _vx.abs() * 0.8;
    } else if (_ballX > 0.86) {
      _ballX = 0.86;
      _vx = -_vx.abs() * 0.8;
    }

    if (_ballY < 0.25) {
      _ballY = 0.25;
      _vy = _vy.abs() * 0.75;
    } else if (_ballY > 0.72) {
      _ballY = 0.72;
      _vy = -_vy.abs() * 0.68;
      _vx *= 0.86;
      if (_vy.abs() < 0.12) {
        _vy = 0;
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _kickBall(GameController controller, {Offset? velocity}) {
    if (controller.state.isSleeping) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Despierta a Chuchi para jugar con la pelota.'),
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }

    setState(() {
      if (velocity != null) {
        _vx = (velocity.dx / 450.0).clamp(-1.4, 1.4);
        _vy = (velocity.dy / 450.0).clamp(-1.5, -0.45);
      } else {
        _vx = (_random.nextBool() ? 1 : -1) * (0.35 + _random.nextDouble() * 0.5);
        _vy = -1.05;
      }
    });

    final now = DateTime.now();
    if (_lastRewardAt == null ||
        now.difference(_lastRewardAt!) >= const Duration(milliseconds: 1400)) {
      _lastRewardAt = now;
      controller.playWithBall();
    }
  }

  void _openMinigamePicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFFFFFBF8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Minijuegos de Chuchi',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF4E342E),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Gana monedas, experiencia y diversión para Chuchi.',
                style: TextStyle(fontSize: 13, color: Color(0xFF795548)),
              ),
              const SizedBox(height: 14),
              _MinigameTile(
                title: 'Atrapa Comida',
                subtitle: 'Atrapa frutas y monedas evitando objetos malos',
                icon: Icons.fastfood_rounded,
                color: const Color(0xFFFF8A65),
                onTap: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FoodDropGame(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              _MinigameTile(
                title: 'Chuchi Jump',
                subtitle: 'Salto infinito por plataformas de tulipanes',
                icon: Icons.arrow_upward_rounded,
                color: const Color(0xFF66BB6A),
                onTap: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ChuchiJumpGame(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              _MinigameTile(
                title: 'Memoria de Tulipanes',
                subtitle: 'Encuentra las 8 parejas antes de que acabe el tiempo',
                icon: Icons.local_florist_rounded,
                color: const Color(0xFFF06292),
                onTap: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TulipMemoryGame(),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();

    return RoomView(
      room: RoomType.playroom,
      foregroundOverlays: [
        LayoutBuilder(
          builder: (_, constraints) {
            final ballLeft = _ballX * constraints.maxWidth - 26;
            final ballTop = _ballY * constraints.maxHeight - 26;
            return Stack(
              children: [
                Positioned(
                  left: ballLeft,
                  top: ballTop,
                  child: GestureDetector(
                    onTap: () => _kickBall(controller),
                    onPanEnd: (details) => _kickBall(
                      controller,
                      velocity: details.velocity.pixelsPerSecond,
                    ),
                    child: const ItemSpriteBadge(
                      assetPath: 'assets/images/items/tools/ball.png',
                      fallbackIcon: Icons.sports_soccer_rounded,
                      color: Color(0xFF42A5F5),
                      size: 52,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
      bottomContent: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            FilledButton.icon(
              onPressed: () => _kickBall(controller),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF42A5F5),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              icon: const Icon(Icons.sports_soccer_rounded),
              label: const Text('Lanzar pelota'),
            ),
            FilledButton.icon(
              onPressed: () => _openMinigamePicker(context),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFF078A8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              ),
              icon: const Icon(Icons.sports_esports_rounded),
              label: const Text('Minijuegos'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MinigameTile extends StatelessWidget {
  const _MinigameTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withValues(alpha: 0.16),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Color(0xFF4E342E),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF795548),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.play_arrow_rounded, color: Color(0xFF8D6E63)),
            ],
          ),
        ),
      ),
    );
  }
}
