import 'package:flutter/material.dart';

/// Muestra el sprite PNG de un objeto y usa un icono estilizado como respaldo.
class ItemSpriteBadge extends StatelessWidget {
  const ItemSpriteBadge({
    super.key,
    required this.assetPath,
    required this.fallbackIcon,
    required this.color,
    this.size = 46,
  });

  final String assetPath;
  final IconData fallbackIcon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) {
          return Container(
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(
              fallbackIcon,
              color: color,
              size: size * 0.54,
            ),
          );
        },
      ),
    );
  }
}
