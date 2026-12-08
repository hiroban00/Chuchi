import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants/item_catalog.dart';
import '../models/clothing_item.dart';
import '../widgets/chuchi/chuchi_character.dart';
import '../widgets/common/item_sprite_badge.dart';
import 'shop_screen.dart';

/// Armario para vestir y quitar prendas compradas con vista previa en vivo.
class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  ClothingSlot? _selectedSlot;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final ownedIds = controller.state.ownedClothingIds;
    final equippedMap = controller.state.equippedClothing;

    final ownedItems = ItemCatalog.clothes
        .where((item) => ownedIds.contains(item.id))
        .where((item) => _selectedSlot == null || item.slot == _selectedSlot)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F6),
      appBar: AppBar(
        title: const Text(
          'Armario de Chuchi',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: const Color(0xFFFFECE6),
        actions: [
          if (equippedMap.isNotEmpty)
            TextButton.icon(
              onPressed: controller.unequipAllClothing,
              icon: const Icon(Icons.layers_clear_rounded, size: 18),
              label: const Text('Quitar todo'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Vista previa de Chuchi con la ropa equipada actualmente.
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFECEF), Color(0xFFE8F5E9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Center(
              child: ChuchiCharacter(
                mood: controller.currentMood,
                equippedItems: controller.equippedItems,
                size: 165,
              ),
            ),
          ),

          // Filtros por categoría.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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

          // Lista/cuadrícula de prendas compradas.
          Expanded(
            child: ownedItems.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.checkroom_rounded,
                            size: 54,
                            color: Color(0xFFBCAAA4),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            ownedIds.isEmpty
                                ? 'Aún no has comprado ropa para Chuchi.'
                                : 'No tienes prendas en esta categoría.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6D4C41),
                            ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const ShopScreen(initialTabIndex: 2),
                                ),
                              );
                            },
                            icon: const Icon(Icons.storefront_rounded),
                            label: const Text('Ir a la tienda de ropa'),
                          ),
                        ],
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: ownedItems.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.05,
                    ),
                    itemBuilder: (_, index) {
                      final item = ownedItems[index];
                      final isEquipped = equippedMap[item.slot] == item.id;

                      return Material(
                        color: isEquipped
                            ? const Color(0xFFFCE4EC)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => controller.toggleEquipClothing(item.id),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isEquipped
                                    ? const Color(0xFFF078A8)
                                    : const Color(0xFFE0E0E0),
                                width: isEquipped ? 2 : 1.2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ItemSpriteBadge(
                                  assetPath: item.assetPath,
                                  fallbackIcon: item.fallbackIcon,
                                  color: item.primaryColor,
                                  size: 50,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item.name,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    color: Color(0xFF4E342E),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isEquipped ? 'Puesto (toca para quitar)' : 'Equipar',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isEquipped
                                        ? const Color(0xFFC2185B)
                                        : const Color(0xFF8D6E63),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
