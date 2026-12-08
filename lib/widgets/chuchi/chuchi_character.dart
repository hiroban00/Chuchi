import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../models/chuchi_mood.dart';
import '../../models/clothing_item.dart';
import 'chuchi_fallback_painter.dart';
import 'clothing_fallback_layer.dart';

/// Personaje Chuchi con arquitectura por capas (Stack), respiración idle y reacción al tacto.
class ChuchiCharacter extends StatefulWidget {
  const ChuchiCharacter({
    super.key,
    required this.mood,
    this.equippedItems = const {},
    this.size = 240,
    this.overlays = const [],
    this.onTap,
  });

  final ChuchiMood mood;
  final Map<ClothingSlot, ClothingItem> equippedItems;
  final double size;
  final List<Widget> overlays;
  final VoidCallback? onTap;

  /// Orden fijo de renderizado desde el cuerpo hacia el frente.
  static const List<ClothingSlot> layerOrder = [
    ClothingSlot.suit,
    ClothingSlot.shirt,
    ClothingSlot.glasses,
    ClothingSlot.hat,
    ClothingSlot.accessory,
  ];

  @override
  State<ChuchiCharacter> createState() => _ChuchiCharacterState();
}

class _ChuchiCharacterState extends State<ChuchiCharacter>
    with TickerProviderStateMixin {
  late final AnimationController _breathController;
  late final Animation<double> _breathScaleY;
  late final AnimationController _tapController;
  late final Animation<double> _tapBounce;
  bool _showHeart = false;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _breathScaleY = Tween<double>(begin: 0.985, end: 1.02).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );

    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );

    _tapBounce = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.08), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 0.96), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.96, end: 1.0), weight: 30),
    ]).animate(
      CurvedAnimation(parent: _tapController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _breathController.dispose();
    _tapController.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    widget.onTap?.call();
    _tapController.forward(from: 0);
    if (widget.mood != ChuchiMood.sleeping) {
      setState(() => _showHeart = true);
      await Future<void>.delayed(const Duration(milliseconds: 550));
      if (mounted) {
        setState(() => _showHeart = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_breathScaleY, _tapBounce]),
        builder: (context, child) {
          final breathY = _breathScaleY.value;
          final bounce = _tapBounce.value;
          return Transform.scale(
            scaleX: (2.0 - breathY) * bounce,
            scaleY: breathY * bounce,
            alignment: Alignment.bottomCenter,
            child: child,
          );
        },
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Capa 0: Sprite base de Chuchi según estado de ánimo.
              Positioned.fill(
                child: Image.asset(
                  AppAssets.chuchiSprite(widget.mood),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => CustomPaint(
                    painter: ChuchiFallbackPainter(mood: widget.mood),
                  ),
                ),
              ),

              // Capas 1..5: Vestimenta y accesorios superpuestos en orden Z-index.
              for (final slot in ChuchiCharacter.layerOrder)
                if (widget.equippedItems[slot] != null)
                  Positioned.fill(
                    child: Image.asset(
                      widget.equippedItems[slot]!.assetPath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => ClothingFallbackLayer(
                        item: widget.equippedItems[slot]!,
                      ),
                    ),
                  ),

              // Indicador flotante de sueño cuando Chuchi está dormido.
              if (widget.mood == ChuchiMood.sleeping)
                const Positioned(
                  top: 8,
                  right: 16,
                  child: _SleepBubble(),
                ),

              // Corazón flotante al acariciar a Chuchi.
              Positioned(
                top: -6,
                child: AnimatedOpacity(
                  opacity: _showHeart ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 220),
                  child: const Icon(
                    Icons.favorite_rounded,
                    color: Color(0xFFF078A8),
                    size: 34,
                  ),
                ),
              ),

              // Capas superiores opcionales (espuma, partículas, etc.).
              ...widget.overlays,
            ],
          ),
        ),
      ),
    );
  }
}

class _SleepBubble extends StatelessWidget {
  const _SleepBubble();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xE63949AB),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text(
        'Zzz...',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
    );
  }
}
