import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/game_controller.dart';
import '../../models/room_type.dart';
import 'room_view.dart';

class BedroomRoom extends StatelessWidget {
  const BedroomRoom({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final isSleeping = controller.state.isSleeping;
    final energy = controller.state.energy.round();

    return RoomView(
      room: RoomType.bedroom,
      roomOverlays: [
        // Oscurecimiento suave cuando la lámpara está apagada.
        IgnorePointer(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            color: isSleeping
                ? const Color(0x9E10194A)
                : Colors.transparent,
          ),
        ),
      ],
      bottomContent: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                isSleeping
                    ? 'Energía: $energy% · Recuperando energía...'
                    : 'Energía: $energy% · Apaga la lámpara para dormir',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF283593),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Material(
              color: isSleeping
                  ? const Color(0xFF3949AB)
                  : const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(24),
              elevation: 4,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: controller.toggleSleep,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isSleeping
                          ? const Color(0xFF9FA8DA)
                          : const Color(0xFFFFCA28),
                      width: 2,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSleeping
                            ? Icons.lightbulb_outline_rounded
                            : Icons.lightbulb_rounded,
                        color: isSleeping
                            ? Colors.white
                            : const Color(0xFFF57F17),
                        size: 26,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isSleeping ? 'Encender lámpara' : 'Apagar lámpara',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: isSleeping
                              ? Colors.white
                              : const Color(0xFF5D4037),
                        ),
                      ),
                    ],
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
