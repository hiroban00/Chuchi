import 'package:flutter/material.dart';

import '../../models/clothing_item.dart';
import '../../models/consumable_item.dart';

/// Catálogo maestro de comidas y pociones compartido entre habitaciones y tienda.
abstract final class ItemCatalog {
  static const List<FoodItem> foods = [
    FoodItem(
      id: 'apple',
      name: 'Manzana',
      assetPath: 'assets/images/items/food/apple.png',
      price: 10,
      hungerRestore: 16,
      healthDelta: 3,
      xpGain: 6,
      fallbackColor: Color(0xFFE53935),
      fallbackIcon: Icons.eco_rounded,
    ),
    FoodItem(
      id: 'strawberry',
      name: 'Fresa',
      assetPath: 'assets/images/items/food/strawberry.png',
      price: 12,
      hungerRestore: 14,
      funDelta: 5,
      xpGain: 6,
      fallbackColor: Color(0xFFEC407A),
      fallbackIcon: Icons.favorite_rounded,
    ),
    FoodItem(
      id: 'carrot',
      name: 'Zanahoria',
      assetPath: 'assets/images/items/food/carrot.png',
      price: 15,
      hungerRestore: 20,
      healthDelta: 5,
      xpGain: 8,
      fallbackColor: Color(0xFFFB8C00),
      fallbackIcon: Icons.spa_rounded,
    ),
    FoodItem(
      id: 'milk',
      name: 'Leche tibia',
      assetPath: 'assets/images/items/food/milk.png',
      price: 18,
      hungerRestore: 22,
      energyDelta: 6,
      xpGain: 8,
      fallbackColor: Color(0xFF42A5F5),
      fallbackIcon: Icons.local_drink_rounded,
    ),
    FoodItem(
      id: 'burger',
      name: 'Hamburguesa',
      assetPath: 'assets/images/items/food/burger.png',
      price: 25,
      hungerRestore: 38,
      healthDelta: -2,
      funDelta: 4,
      xpGain: 12,
      fallbackColor: Color(0xFF8D6E63),
      fallbackIcon: Icons.lunch_dining_rounded,
    ),
    FoodItem(
      id: 'cake',
      name: 'Pastel',
      assetPath: 'assets/images/items/food/cake.png',
      price: 30,
      hungerRestore: 30,
      funDelta: 12,
      xpGain: 12,
      fallbackColor: Color(0xFFF06292),
      fallbackIcon: Icons.cake_rounded,
    ),
    FoodItem(
      id: 'gingerbread',
      name: 'Galleta Jengibre',
      assetPath: 'assets/images/items/food/gingerbread.png',
      price: 16,
      hungerRestore: 22,
      funDelta: 8,
      xpGain: 10,
      fallbackColor: Color(0xFFA1662F),
      fallbackIcon: Icons.cookie_rounded,
    ),
    FoodItem(
      id: 'hot_chocolate',
      name: 'Chocolate Caliente',
      assetPath: 'assets/images/items/food/hot_chocolate.png',
      price: 20,
      hungerRestore: 20,
      healthDelta: 4,
      energyDelta: 10,
      xpGain: 10,
      fallbackColor: Color(0xFF6D4C41),
      fallbackIcon: Icons.local_cafe_rounded,
    ),
    FoodItem(
      id: 'candy_cane',
      name: 'Bastón Caramelo',
      assetPath: 'assets/images/items/food/candy_cane.png',
      price: 12,
      hungerRestore: 12,
      funDelta: 10,
      xpGain: 7,
      fallbackColor: Color(0xFFD32F2F),
      fallbackIcon: Icons.celebration_rounded,
    ),
  ];

  static const List<PotionItem> potions = [
    PotionItem(
      id: 'health_potion',
      name: 'Poción de Salud',
      description: '+55 Salud',
      assetPath: 'assets/images/items/potions/health_potion.png',
      price: 25,
      healthRestore: 55,
      xpGain: 10,
      liquidColor: Color(0xFF66BB6A),
    ),
    PotionItem(
      id: 'energy_potion',
      name: 'Poción de Energía',
      description: '+55 Energía',
      assetPath: 'assets/images/items/potions/energy_potion.png',
      price: 25,
      energyRestore: 55,
      xpGain: 10,
      liquidColor: Color(0xFFFFCA28),
    ),
    PotionItem(
      id: 'hunger_potion',
      name: 'Poción de Saciedad',
      description: '+55 Comida',
      assetPath: 'assets/images/items/potions/hunger_potion.png',
      price: 25,
      hungerRestore: 55,
      xpGain: 10,
      liquidColor: Color(0xFFFF7043),
    ),
    PotionItem(
      id: 'max_potion',
      name: 'Elixir Total',
      description: 'Restaura todo al 100%',
      assetPath: 'assets/images/items/potions/max_potion.png',
      price: 65,
      healthRestore: 100,
      energyRestore: 100,
      hungerRestore: 100,
      funRestore: 100,
      cleanlinessRestore: 100,
      xpGain: 20,
      liquidColor: Color(0xFFAB47BC),
    ),
  ];

  static const List<ClothingItem> clothes = [
    // Sombreros
    ClothingItem(
      id: 'hat_cap',
      name: 'Gorra Rosa',
      slot: ClothingSlot.hat,
      assetPath: 'assets/images/clothes/hats/hat_cap.png',
      price: 45,
      primaryColor: Color(0xFFF06292),
      fallbackIcon: Icons.sports_baseball_rounded,
    ),
    ClothingItem(
      id: 'hat_crown',
      name: 'Corona Real',
      slot: ClothingSlot.hat,
      assetPath: 'assets/images/clothes/hats/hat_crown.png',
      price: 120,
      primaryColor: Color(0xFFFFCA28),
      fallbackIcon: Icons.workspace_premium_rounded,
    ),
    ClothingItem(
      id: 'hat_beanie',
      name: 'Gorrito Tejido',
      slot: ClothingSlot.hat,
      assetPath: 'assets/images/clothes/hats/hat_beanie.png',
      price: 55,
      primaryColor: Color(0xFFBA68C8),
      fallbackIcon: Icons.ac_unit_rounded,
    ),

    // Gafas
    ClothingItem(
      id: 'glasses_sunglasses',
      name: 'Gafas de Sol',
      slot: ClothingSlot.glasses,
      assetPath: 'assets/images/clothes/glasses/glasses_sunglasses.png',
      price: 50,
      primaryColor: Color(0xFF263238),
      fallbackIcon: Icons.dark_mode_rounded,
    ),
    ClothingItem(
      id: 'glasses_round',
      name: 'Gafas Redondas',
      slot: ClothingSlot.glasses,
      assetPath: 'assets/images/clothes/glasses/glasses_round.png',
      price: 40,
      primaryColor: Color(0xFF8D6E63),
      fallbackIcon: Icons.visibility_rounded,
    ),

    // Camisetas
    ClothingItem(
      id: 'shirt_hoodie',
      name: 'Sudadera Pastel',
      slot: ClothingSlot.shirt,
      assetPath: 'assets/images/clothes/shirts/shirt_hoodie.png',
      price: 70,
      primaryColor: Color(0xFF81D4FA),
      fallbackIcon: Icons.checkroom_rounded,
    ),
    ClothingItem(
      id: 'shirt_striped',
      name: 'Camisa a Rayas',
      slot: ClothingSlot.shirt,
      assetPath: 'assets/images/clothes/shirts/shirt_striped.png',
      price: 65,
      primaryColor: Color(0xFFEF5350),
      fallbackIcon: Icons.checkroom_rounded,
    ),

    // Trajes completos
    ClothingItem(
      id: 'suit_superhero',
      name: 'Traje Super Chuchi',
      slot: ClothingSlot.suit,
      assetPath: 'assets/images/clothes/suits/suit_superhero.png',
      price: 140,
      primaryColor: Color(0xFF42A5F5),
      fallbackIcon: Icons.flash_on_rounded,
    ),
    ClothingItem(
      id: 'suit_pajamas',
      name: 'Pijama de Tulipanes',
      slot: ClothingSlot.suit,
      assetPath: 'assets/images/clothes/suits/suit_pajamas.png',
      price: 95,
      primaryColor: Color(0xFFF48FB1),
      fallbackIcon: Icons.local_florist_rounded,
    ),

    // Accesorios
    ClothingItem(
      id: 'acc_bowtie',
      name: 'Moño Elegante',
      slot: ClothingSlot.accessory,
      assetPath: 'assets/images/clothes/accessories/acc_bowtie.png',
      price: 35,
      primaryColor: Color(0xFFE53935),
      fallbackIcon: Icons.auto_awesome_rounded,
    ),
    ClothingItem(
      id: 'acc_scarf',
      name: 'Bufanda Suave',
      slot: ClothingSlot.accessory,
      assetPath: 'assets/images/clothes/accessories/acc_scarf.png',
      price: 45,
      primaryColor: Color(0xFF26A69A),
      fallbackIcon: Icons.waves_rounded,
    ),

    // Colección Navidad
    ClothingItem(
      id: 'hat_santa',
      name: 'Gorro de Santa',
      slot: ClothingSlot.hat,
      assetPath: 'assets/images/clothes/hats/hat_santa.png',
      price: 60,
      primaryColor: Color(0xFFD32F2F),
      fallbackIcon: Icons.ac_unit_rounded,
    ),
    ClothingItem(
      id: 'hat_reindeer',
      name: 'Cuernos de Reno',
      slot: ClothingSlot.hat,
      assetPath: 'assets/images/clothes/hats/hat_reindeer.png',
      price: 65,
      primaryColor: Color(0xFF8D6E63),
      fallbackIcon: Icons.park_rounded,
    ),
    ClothingItem(
      id: 'shirt_christmas',
      name: 'Suéter Navideño',
      slot: ClothingSlot.shirt,
      assetPath: 'assets/images/clothes/shirts/shirt_christmas.png',
      price: 80,
      primaryColor: Color(0xFF2E7D32),
      fallbackIcon: Icons.ac_unit_rounded,
    ),
    ClothingItem(
      id: 'suit_santa',
      name: 'Traje de Santa',
      slot: ClothingSlot.suit,
      assetPath: 'assets/images/clothes/suits/suit_santa.png',
      price: 130,
      primaryColor: Color(0xFFC62828),
      fallbackIcon: Icons.card_giftcard_rounded,
    ),
    ClothingItem(
      id: 'acc_scarf_xmas',
      name: 'Bufanda Navideña',
      slot: ClothingSlot.accessory,
      assetPath: 'assets/images/clothes/accessories/acc_scarf_xmas.png',
      price: 50,
      primaryColor: Color(0xFFC62828),
      fallbackIcon: Icons.ac_unit_rounded,
    ),
  ];

  static FoodItem? findFood(String id) {
    for (final item in foods) {
      if (item.id == id) return item;
    }
    return null;
  }

  static PotionItem? findPotion(String id) {
    for (final item in potions) {
      if (item.id == id) return item;
    }
    return null;
  }

  static ClothingItem? findClothing(String id) {
    for (final item in clothes) {
      if (item.id == id) return item;
    }
    return null;
  }
}
