import 'package:flutter/material.dart';

/// Habitaciones navegables del juego en orden cíclico de desplazamiento lateral.
enum RoomType {
  kitchen,
  bathroom,
  lab,
  bedroom,
  playroom;

  String get title => switch (this) {
        RoomType.kitchen => 'Cocina',
        RoomType.bathroom => 'Baño',
        RoomType.lab => 'Laboratorio',
        RoomType.bedroom => 'Dormitorio',
        RoomType.playroom => 'Sala de Juegos',
      };

  IconData get icon => switch (this) {
        RoomType.kitchen => Icons.restaurant_rounded,
        RoomType.bathroom => Icons.bathtub_rounded,
        RoomType.lab => Icons.science_rounded,
        RoomType.bedroom => Icons.bedtime_rounded,
        RoomType.playroom => Icons.sports_esports_rounded,
      };

  List<Color> get gradientColors => switch (this) {
        RoomType.kitchen => const [Color(0xFFFFF3E0), Color(0xFFFFCCBC)],
        RoomType.bathroom => const [Color(0xFFE0F7FA), Color(0xFFB2EBF2)],
        RoomType.lab => const [Color(0xFFEDE7F6), Color(0xFFD1C4E9)],
        RoomType.bedroom => const [Color(0xFFE8EAF6), Color(0xFFC5CAE9)],
        RoomType.playroom => const [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
      };

  Color get floorColor => switch (this) {
        RoomType.kitchen => const Color(0xFFE6A57E),
        RoomType.bathroom => const Color(0xFF80DEEA),
        RoomType.lab => const Color(0xFF9575CD),
        RoomType.bedroom => const Color(0xFF7986CB),
        RoomType.playroom => const Color(0xFF81C784),
      };

  static RoomType fromName(String? value) {
    return RoomType.values.firstWhere(
      (room) => room.name == value,
      orElse: () => RoomType.kitchen,
    );
  }
}
