import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/game_controller.dart';
import '../../core/constants/app_assets.dart';
import '../../models/chuchi_mood.dart';
import '../../models/room_type.dart';
import '../../widgets/chuchi/chuchi_character.dart';
import '../../widgets/rooms/tulip_decor.dart';

/// Contenedor visual compartido para las habitaciones interactivas de Chuchi.
class RoomView extends StatelessWidget {
  const RoomView({
    super.key,
    required this.room,
    this.phaseHint = '',
    this.bottomContent,
    this.characterBuilder,
    this.chuchiOverlays = const [],
    this.roomOverlays = const [],
    this.foregroundOverlays = const [],
    this.moodOverride,
  });

  final RoomType room;
  final String phaseHint;
  final Widget? bottomContent;
  final Widget Function(BuildContext context, Widget chuchiWidget)?
      characterBuilder;
  final List<Widget> chuchiOverlays;
  final List<Widget> roomOverlays;
  final List<Widget> foregroundOverlays;
  final ChuchiMood? moodOverride;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final mood = moodOverride ?? controller.currentMood;

    final chuchiWidget = ChuchiCharacter(
      mood: mood,
      equippedItems: controller.equippedItems,
      size: 230,
      overlays: chuchiOverlays,
      onTap: () {
        final rewarded = controller.petChuchi();
        if (controller.state.isSleeping) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Chuchi está durmiendo profundamente.'),
                duration: Duration(seconds: 1),
              ),
            );
        } else if (rewarded) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text(
                  '¡A Chuchi le encantan las caricias! (+4 Diversión, +4 XP)',
                ),
                duration: Duration(seconds: 1),
              ),
            );
        }
      },
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        // Fondo con degradado por habitación y soporte automático para imagen PNG.
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: room.gradientColors,
            ),
          ),
          child: Image.asset(
            AppAssets.roomBackground(room),
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),

        // Suelo inferior de la habitación.
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: 165,
            decoration: BoxDecoration(
              color: room.floorColor.withValues(alpha: 0.45),
              border: Border(
                top: BorderSide(
                  color: Colors.white.withValues(alpha: 0.6),
                  width: 3,
                ),
              ),
            ),
          ),
        ),

        // Decoración ambiental de tulipanes (con modo navideño) en paredes y esquinas.
        TulipDecorLayer(
          room: room,
          christmasMode: controller.state.christmasMode,
        ),

        // Capas extra de la habitación (ej. oscuridad del dormitorio, lámpara).
        ...roomOverlays,

        // Contenido principal: estado, personaje interactivo y bandeja inferior.
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(top: 120, bottom: 56),
            child: Column(
              children: [
                const Spacer(),
                _MoodChip(mood: mood),
                const SizedBox(height: 6),
                characterBuilder != null
                    ? characterBuilder!(context, chuchiWidget)
                    : chuchiWidget,
                const SizedBox(height: 12),
                bottomContent ??
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 28),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        phaseHint,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF5D4037),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),

        // Capas interactivas frontales (ej. pelota en Sala de Juegos).
        ...foregroundOverlays,
      ],
    );
  }
}

class _MoodChip extends StatelessWidget {
  const _MoodChip({required this.mood});

  final ChuchiMood mood;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (mood) {
      ChuchiMood.happy => (const Color(0xFFE8F5E9), const Color(0xFF2E7D32)),
      ChuchiMood.hungry => (const Color(0xFFFFF3E0), const Color(0xFFE65100)),
      ChuchiMood.dirty => (const Color(0xFFEFEBE9), const Color(0xFF5D4037)),
      ChuchiMood.sick => (const Color(0xFFFFEBEE), const Color(0xFFC62828)),
      ChuchiMood.sleeping => (const Color(0xFFE8EAF6), const Color(0xFF283593)),
      ChuchiMood.eating => (const Color(0xFFFCE4EC), const Color(0xFFC2185B)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Text(
        'Chuchi · ${mood.label}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
