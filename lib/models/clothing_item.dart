import 'package:flutter/material.dart';

/// Ranuras disponibles para vestir a Chuchi en orden de superposición (Z-index).
enum ClothingSlot {
  suit,
  shirt,
  glasses,
  hat,
  accessory;

  String get label => switch (this) {
        ClothingSlot.suit => 'Trajes',
        ClothingSlot.shirt => 'Camisetas',
        ClothingSlot.glasses => 'Gafas',
        ClothingSlot.hat => 'Sombreros',
        ClothingSlot.accessory => 'Accesorios',
      };

  static ClothingSlot? fromName(String? value) {
    for (final slot in ClothingSlot.values) {
      if (slot.name == value) return slot;
    }
    return null;
  }
}

/// Representa una prenda o accesorio superponible sobre Chuchi.
class ClothingItem {
  const ClothingItem({
    required this.id,
    required this.name,
    required this.slot,
    required this.assetPath,
    required this.price,
    required this.primaryColor,
    required this.fallbackIcon,
  });

  final String id;
  final String name;
  final ClothingSlot slot;
  final String assetPath;
  final int price;
  final Color primaryColor;
  final IconData fallbackIcon;
}
