import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/game_controller.dart';
import '../../core/constants/item_catalog.dart';
import '../../models/consumable_item.dart';
import '../../models/room_type.dart';
import '../../widgets/common/item_sprite_badge.dart';
import 'room_view.dart';

class LabRoom extends StatelessWidget {
  const LabRoom({super.key});

  void _administerPotion(
    BuildContext context,
    GameController controller,
    PotionItem potion,
  ) {
    final used = controller.usePotion(potion.id);
    if (!used) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('¡${potion.name} aplicada! (${potion.description})'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final inventory = controller.state.potionInventory;
    final availablePotions = ItemCatalog.potions
        .where((potion) => (inventory[potion.id] ?? 0) > 0)
        .toList();

    return RoomView(
      room: RoomType.lab,
      characterBuilder: (ctx, chuchiWidget) {
        return DragTarget<String>(
          onWillAcceptWithDetails: (_) => true,
          onAcceptWithDetails: (details) {
            final potion = ItemCatalog.findPotion(details.data);
            if (potion != null) {
              _administerPotion(ctx, controller, potion);
            }
          },
          builder: (_, candidateData, __) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: candidateData.isNotEmpty
                    ? const Color(0x339575CD)
                    : Colors.transparent,
              ),
              child: chuchiWidget,
            );
          },
        );
      },
      bottomContent: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: availablePotions.isEmpty
            ? Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text(
                  'Sin pociones en el estante · Compra más en la Tienda (Fase 4)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4A148C),
                  ),
                ),
              )
            : SizedBox(
                height: 92,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  shrinkWrap: true,
                  itemCount: availablePotions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, index) {
                    final potion = availablePotions[index];
                    final qty = inventory[potion.id] ?? 0;
                    return _PotionFlaskCard(
                      potion: potion,
                      quantity: qty,
                      onTap: () =>
                          _administerPotion(context, controller, potion),
                    );
                  },
                ),
              ),
      ),
    );
  }
}

class _PotionFlaskCard extends StatelessWidget {
  const _PotionFlaskCard({
    required this.potion,
    required this.quantity,
    required this.onTap,
  });

  final PotionItem potion;
  final int quantity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badge = ItemSpriteBadge(
      assetPath: potion.assetPath,
      fallbackIcon: Icons.science_rounded,
      color: potion.liquidColor,
      size: 42,
    );

    return Draggable<String>(
      data: potion.id,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(scale: 1.2, child: badge),
      ),
      child: Material(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            width: 118,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: potion.liquidColor.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                badge,
                const SizedBox(height: 4),
                Text(
                  potion.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF311B92),
                  ),
                ),
                Text(
                  'x$quantity · Arrastra/toca',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF5E35B1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
