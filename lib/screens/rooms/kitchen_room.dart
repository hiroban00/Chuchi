import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/game_controller.dart';
import '../../core/constants/item_catalog.dart';
import '../../models/chuchi_mood.dart';
import '../../models/consumable_item.dart';
import '../../models/room_type.dart';
import '../../widgets/common/item_sprite_badge.dart';
import 'room_view.dart';

class KitchenRoom extends StatefulWidget {
  const KitchenRoom({super.key});

  @override
  State<KitchenRoom> createState() => _KitchenRoomState();
}

class _KitchenRoomState extends State<KitchenRoom> {
  String? _selectedFoodId;
  bool _isFoodHovering = false;

  FoodItem? _resolveActiveFood(Map<String, int> inventory) {
    if (_selectedFoodId != null && (inventory[_selectedFoodId] ?? 0) > 0) {
      return ItemCatalog.findFood(_selectedFoodId!);
    }
    for (final entry in inventory.entries) {
      if (entry.value > 0) {
        final found = ItemCatalog.findFood(entry.key);
        if (found != null) return found;
      }
    }
    return null;
  }

  void _openFridge(BuildContext context, GameController controller) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFFFFFBF8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Consumer<GameController>(
          builder: (_, liveController, __) {
            final inventory = liveController.state.foodInventory;
            final availableFoods = ItemCatalog.foods
                .where((food) => (inventory[food.id] ?? 0) > 0)
                .toList();

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.kitchen_rounded, color: Color(0xFF5D4037)),
                      SizedBox(width: 8),
                      Text(
                        'Nevera de Chuchi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF4E342E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Elige un alimento para ponerlo en el plato.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF795548)),
                  ),
                  const SizedBox(height: 12),
                  if (availableFoods.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'Tu nevera está vacía. Compra más comida en la Tienda (Fase 4).',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6D4C41),
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: GridView.builder(
                        shrinkWrap: true,
                        itemCount: availableFoods.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.92,
                        ),
                        itemBuilder: (_, index) {
                          final food = availableFoods[index];
                          final qty = inventory[food.id] ?? 0;
                          final isSelected = _selectedFoodId == food.id;

                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              setState(() => _selectedFoodId = food.id);
                              Navigator.of(ctx).pop();
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFFFE0B2)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFFFF8A65)
                                      : const Color(0xFFE0E0E0),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ItemSpriteBadge(
                                    assetPath: food.assetPath,
                                    fallbackIcon: food.fallbackIcon,
                                    color: food.fallbackColor,
                                    size: 42,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    food.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'x$qty · +${food.hungerRestore.round()}%',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF795548),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final inventory = controller.state.foodInventory;
    final activeFood = _resolveActiveFood(inventory);
    final activeQty = activeFood != null ? (inventory[activeFood.id] ?? 0) : 0;

    return RoomView(
      room: RoomType.kitchen,
      moodOverride: _isFoodHovering && !controller.state.isSleeping
          ? ChuchiMood.eating
          : null,
      characterBuilder: (ctx, chuchiWidget) {
        return DragTarget<String>(
          onWillAcceptWithDetails: (details) {
            if (controller.state.isSleeping) return false;
            if (!_isFoodHovering) {
              setState(() => _isFoodHovering = true);
            }
            return true;
          },
          onLeave: (_) {
            if (_isFoodHovering) {
              setState(() => _isFoodHovering = false);
            }
          },
          onAcceptWithDetails: (details) {
            setState(() => _isFoodHovering = false);
            final fed = controller.feedFood(details.data);
            if (!fed) {
              ScaffoldMessenger.of(ctx)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text('Despierta a Chuchi antes de darle comida.'),
                    duration: Duration(seconds: 2),
                  ),
                );
            }
          },
          builder: (_, candidateData, __) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: candidateData.isNotEmpty
                    ? const Color(0x33FF8A65)
                    : Colors.transparent,
              ),
              child: chuchiWidget,
            );
          },
        );
      },
      bottomContent: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _KitchenActionButton(
              icon: Icons.kitchen_rounded,
              label: 'Nevera',
              color: const Color(0xFF42A5F5),
              onTap: () => _openFridge(context, controller),
            ),
            if (activeFood != null)
              _DraggableFoodPlate(
                food: activeFood,
                quantity: activeQty,
                disabled: controller.state.isSleeping,
              )
            else
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text(
                  'Sin comida',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF795548),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DraggableFoodPlate extends StatelessWidget {
  const _DraggableFoodPlate({
    required this.food,
    required this.quantity,
    required this.disabled,
  });

  final FoodItem food;
  final int quantity;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final badge = ItemSpriteBadge(
      assetPath: food.assetPath,
      fallbackIcon: food.fallbackIcon,
      color: food.fallbackColor,
      size: 52,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Draggable<String>(
          data: food.id,
          maxSimultaneousDrags: disabled ? 0 : 1,
          feedback: Material(
            color: Colors.transparent,
            child: Transform.scale(scale: 1.2, child: badge),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: badge),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFFFAB91), width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A000000),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                badge,
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: Color(0xFF4E342E),
                      ),
                    ),
                    Text(
                      'Arrastra a Chuchi (x$quantity)',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF8D6E63),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _KitchenActionButton extends StatelessWidget {
  const _KitchenActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(20),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: Color(0xFF4E342E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
