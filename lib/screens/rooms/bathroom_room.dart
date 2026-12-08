import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/game_controller.dart';
import '../../models/room_type.dart';
import '../../widgets/common/item_sprite_badge.dart';
import 'room_view.dart';

class BathroomRoom extends StatefulWidget {
  const BathroomRoom({super.key});

  @override
  State<BathroomRoom> createState() => _BathroomRoomState();
}

class _BathroomRoomState extends State<BathroomRoom> {
  double _foamLevel = 0.0;
  bool _isRinsing = false;
  DateTime? _lastSoapTick;
  Timer? _rinseTimer;

  @override
  void dispose() {
    _rinseTimer?.cancel();
    super.dispose();
  }

  void _handleSoapMove(GameController controller) {
    if (controller.state.isSleeping) return;
    final now = DateTime.now();
    if (_lastSoapTick != null &&
        now.difference(_lastSoapTick!) < const Duration(milliseconds: 110)) {
      return;
    }
    _lastSoapTick = now;

    setState(() {
      _foamLevel = (_foamLevel + 0.14).clamp(0.0, 1.0);
    });
    controller.scrubWithSoap(cleanlinessGain: 4.5);
  }

  void _triggerShowerRinse(BuildContext context, GameController controller) {
    if (controller.state.isSleeping) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Despierta a Chuchi antes de ducharlo.'),
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }

    _rinseTimer?.cancel();
    setState(() => _isRinsing = true);

    var ticks = 0;
    _rinseTimer = Timer.periodic(const Duration(milliseconds: 140), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      ticks += 1;
      setState(() {
        _foamLevel = (_foamLevel - 0.2).clamp(0.0, 1.0);
      });
      if (ticks >= 6 || _foamLevel <= 0.0) {
        timer.cancel();
        controller.rinseWithShower();
        setState(() {
          _foamLevel = 0.0;
          _isRinsing = false;
        });
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('¡Chuchi quedó limpio y reluciente!'),
              duration: Duration(seconds: 1),
            ),
          );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final cleanliness = controller.state.cleanliness.round();

    return RoomView(
      room: RoomType.bathroom,
      chuchiOverlays: [
        if (_foamLevel > 0.01) _SoapFoamOverlay(intensity: _foamLevel),
        if (_isRinsing) const _ShowerStreamOverlay(),
      ],
      characterBuilder: (ctx, chuchiWidget) {
        return DragTarget<String>(
          onWillAcceptWithDetails: (details) {
            if (controller.state.isSleeping) return false;
            if (details.data == 'soap') {
              _handleSoapMove(controller);
            }
            return true;
          },
          onMove: (details) {
            if (details.data == 'soap') {
              _handleSoapMove(controller);
            }
          },
          onAcceptWithDetails: (details) {
            if (details.data == 'shower') {
              _triggerShowerRinse(ctx, controller);
            }
          },
          builder: (_, candidateData, __) {
            return Stack(
              alignment: Alignment.center,
              children: [
                chuchiWidget,
                if (candidateData.isNotEmpty)
                  IgnorePointer(
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0x884DD0E1),
                          width: 3,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
      bottomContent: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                _foamLevel > 0.2
                    ? 'Higiene: $cleanliness% · Usa la ducha para enjuagar'
                    : 'Higiene: $cleanliness% · Frota el jabón sobre Chuchi',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF006064),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Draggable<String>(
                  data: 'soap',
                  maxSimultaneousDrags: controller.state.isSleeping ? 0 : 1,
                  feedback: const Material(
                    color: Colors.transparent,
                    child: ItemSpriteBadge(
                      assetPath: 'assets/images/items/tools/soap.png',
                      fallbackIcon: Icons.soap_rounded,
                      color: Color(0xFFF06292),
                      size: 56,
                    ),
                  ),
                  child: const _BathToolCard(
                    assetPath: 'assets/images/items/tools/soap.png',
                    fallbackIcon: Icons.soap_rounded,
                    color: Color(0xFFF06292),
                    label: 'Jabón',
                    hint: 'Frota',
                  ),
                ),
                Draggable<String>(
                  data: 'shower',
                  maxSimultaneousDrags: controller.state.isSleeping ? 0 : 1,
                  feedback: const Material(
                    color: Colors.transparent,
                    child: ItemSpriteBadge(
                      assetPath: 'assets/images/items/tools/shower_head.png',
                      fallbackIcon: Icons.shower_rounded,
                      color: Color(0xFF26C6DA),
                      size: 56,
                    ),
                  ),
                  child: GestureDetector(
                    onTap: () => _triggerShowerRinse(context, controller),
                    child: const _BathToolCard(
                      assetPath: 'assets/images/items/tools/shower_head.png',
                      fallbackIcon: Icons.shower_rounded,
                      color: Color(0xFF26C6DA),
                      label: 'Ducha',
                      hint: 'Toca o arrastra',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BathToolCard extends StatelessWidget {
  const _BathToolCard({
    required this.assetPath,
    required this.fallbackIcon,
    required this.color,
    required this.label,
    required this.hint,
  });

  final String assetPath;
  final IconData fallbackIcon;
  final Color color;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ItemSpriteBadge(
            assetPath: assetPath,
            fallbackIcon: fallbackIcon,
            color: color,
            size: 40,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: Color(0xFF004D40),
                ),
              ),
              Text(
                hint,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF546E7A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SoapFoamOverlay extends StatelessWidget {
  const _SoapFoamOverlay({required this.intensity});

  final double intensity;

  @override
  Widget build(BuildContext context) {
    const offsets = [
      Offset(55, 72),
      Offset(152, 65),
      Offset(82, 118),
      Offset(128, 134),
      Offset(64, 152),
      Offset(156, 146),
      Offset(105, 86),
    ];

    return IgnorePointer(
      child: Opacity(
        opacity: intensity,
        child: Stack(
          children: [
            for (var i = 0; i < offsets.length; i++)
              Positioned(
                left: offsets[i].dx,
                top: offsets[i].dy,
                child: Container(
                  width: 24 + (i % 3) * 8,
                  height: 24 + (i % 3) * 8,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFB2EBF2),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ShowerStreamOverlay extends StatelessWidget {
  const _ShowerStreamOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: List.generate(9, (index) {
          final left = 48.0 + (index * 16.0);
          final top = 12.0 + ((index % 3) * 28.0);
          return Positioned(
            left: left,
            top: top,
            child: Container(
              width: 4,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xAA4DD0E1),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          );
        }),
      ),
    );
  }
}
