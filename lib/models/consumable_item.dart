import 'package:flutter/material.dart';

/// Comida disponible en la nevera y tienda.
class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.assetPath,
    required this.price,
    required this.hungerRestore,
    this.healthDelta = 0,
    this.funDelta = 0,
    this.energyDelta = 0,
    this.xpGain = 8,
    required this.fallbackColor,
    required this.fallbackIcon,
  });

  final String id;
  final String name;
  final String assetPath;
  final int price;
  final double hungerRestore;
  final double healthDelta;
  final double funDelta;
  final double energyDelta;
  final int xpGain;
  final Color fallbackColor;
  final IconData fallbackIcon;
}

/// Poción disponible en el laboratorio y tienda.
class PotionItem {
  const PotionItem({
    required this.id,
    required this.name,
    required this.description,
    required this.assetPath,
    required this.price,
    this.healthRestore = 0,
    this.energyRestore = 0,
    this.hungerRestore = 0,
    this.funRestore = 0,
    this.cleanlinessRestore = 0,
    this.xpGain = 10,
    required this.liquidColor,
  });

  final String id;
  final String name;
  final String description;
  final String assetPath;
  final int price;
  final double healthRestore;
  final double energyRestore;
  final double hungerRestore;
  final double funRestore;
  final double cleanlinessRestore;
  final int xpGain;
  final Color liquidColor;
}
