import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/item_catalog.dart';
import '../models/clothing_item.dart';
import '../widgets/common/item_sprite_badge.dart';

/// Tienda dividida en Comida, Pociones y Vestimenta.
class ShopScreen extends StatefulWidget {
  const ShopScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  final int initialTabIndex;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  ClothingSlot? _selectedSlot;

  void _showCoinsWarning(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('No tienes suficientes monedas. ¡Juega o cuida a Chuchi!'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final coins = controller.state.coins;

    return DefaultTabController(
      length: 3,
      initialIndex: widget.initialTabIndex.clamp(0, 2),
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF8F6),
        appBar: AppBar(
          title: const Text(
            'Tienda de Chuchi',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          backgroundColor: const Color(0xFFFFECE6),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 14),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.coinGold, width: 1.5),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: AppColors.coinGold,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$coins',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF5D4037),
                    ),
                  ),
                ],
              ),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.restaurant_rounded), text: 'Comida'),
              Tab(icon: Icon(Icons.science_rounded), text: 'Pociones'),
              Tab(icon: Icon(Icons.checkroom_rounded), text: 'Vestimenta'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildFoodTab(context, controller),
            _buildPotionTab(context, controller),
            _buildClothingTab(context, controller),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodTab(BuildContext context, GameController controller) {
    final inventory = controller.state.foodInventory;
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: ItemCatalog.foods.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final food = ItemCatalog.foods[index];
        final owned = inventory[food.id] ?? 0;
        final canAfford = controller.state.coins >= food.price;

        return _ShopTileCard(
          leading: ItemSpriteBadge(
            assetPath: food.assetPath,
            fallbackIcon: food.fallbackIcon,
            color: food.fallbackColor,
            size: 48,
          ),
          title: food.name,
          subtitle: '+${food.hungerRestore.round()}% Comida · Tienes: x$owned',
          price: food.price,
          actionLabel: 'Comprar',
          enabled: true,
          highlighted: canAfford,
          onPressed: () {
            if (!controller.buyFood(food.id)) {
              _showCoinsWarning(context);
            } else {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text('Compraste ${food.name} para la nevera.'),
                    duration: const Duration(seconds: 1),
                  ),
                );
            }
          },
        );
      },
    );
  }

  Widget _buildPotionTab(BuildContext context, GameController controller) {
    final inventory = controller.state.potionInventory;
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: ItemCatalog.potions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final potion = ItemCatalog.potions[index];
        final owned = inventory[potion.id] ?? 0;
        final canAfford = controller.state.coins >= potion.price;

        return _ShopTileCard(
          leading: ItemSpriteBadge(
            assetPath: potion.assetPath,
            fallbackIcon: Icons.science_rounded,
            color: potion.liquidColor,
            size: 48,
          ),
          title: potion.name,
          subtitle: '${potion.description} · Tienes: x$owned',
          price: potion.price,
          actionLabel: 'Comprar',
          enabled: true,
          highlighted: canAfford,
          onPressed: () {
            if (!controller.buyPotion(potion.id)) {
              _showCoinsWarning(context);
            } else {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text('Compraste ${potion.name} para el laboratorio.'),
                    duration: const Duration(seconds: 1),
                  ),
                );
            }
          },
        );
      },
    );
  }

  Widget _buildClothingTab(BuildContext context, GameController controller) {
    final ownedIds = controller.state.ownedClothingIds;
    final equippedMap = controller.state.equippedClothing;

    final filtered = _selectedSlot == null
        ? ItemCatalog.clothes
        : ItemCatalog.clothes
            .where((item) => item.slot == _selectedSlot)
            .toList();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('Todos'),
                  selected: _selectedSlot == null,
                  onSelected: (_) => setState(() => _selectedSlot = null),
                ),
              ),
              for (final slot in ClothingSlot.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(slot.label),
                    selected: _selectedSlot == slot,
                    onSelected: (_) => setState(() => _selectedSlot = slot),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(14),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, index) {
              final item = filtered[index];
              final isOwned = ownedIds.contains(item.id);
              final isEquipped = equippedMap[item.slot] == item.id;
              final canAfford = controller.state.coins >= item.price;

              return _ShopTileCard(
                leading: ItemSpriteBadge(
                  assetPath: item.assetPath,
                  fallbackIcon: item.fallbackIcon,
                  color: item.primaryColor,
                  size: 48,
                ),
                title: item.name,
                subtitle: item.slot.label,
                price: isOwned ? null : item.price,
                actionLabel: isEquipped
                    ? 'Equipado'
                    : (isOwned ? 'Equipar' : 'Comprar'),
                enabled: true,
                highlighted: isOwned ? !isEquipped : canAfford,
                onPressed: () {
                  if (isOwned) {
                    controller.toggleEquipClothing(item.id);
                  } else if (!controller.buyClothing(item.id)) {
                    _showCoinsWarning(context);
                  } else {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text('¡Compraste y equipaste ${item.name}!'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ShopTileCard extends StatelessWidget {
  const _ShopTileCard({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.actionLabel,
    required this.enabled,
    required this.highlighted,
    required this.onPressed,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final int? price;
  final String actionLabel;
  final bool enabled;
  final bool highlighted;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3D5CE)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          leading,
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
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8D6E63),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: enabled ? onPressed : null,
            style: FilledButton.styleFrom(
              backgroundColor: highlighted
                  ? const Color(0xFFF078A8)
                  : const Color(0xFFBCAAA4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (price != null) ...[
                  const Icon(Icons.monetization_on_rounded, size: 16),
                  const SizedBox(width: 4),
                  Text('$price'),
                ] else
                  Text(actionLabel),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
