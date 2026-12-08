import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../models/room_type.dart';
import '../services/offline_progress_service.dart';
import '../widgets/hud/top_status_hud.dart';
import 'rooms/bathroom_room.dart';
import 'rooms/bedroom_room.dart';
import 'rooms/kitchen_room.dart';
import 'rooms/lab_room.dart';
import 'rooms/playroom_room.dart';
import 'shop_screen.dart';
import 'wardrobe_screen.dart';

/// Pantalla principal que coordina las habitaciones, el HUD superior,
/// las flechas laterales y los avisos de tiempo offline / subida de nivel.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final PageController _pageController;
  bool _dialogVisible = false;

  @override
  void initState() {
    super.initState();
    final initialIndex = context.read<GameController>().currentRoomIndex;
    _pageController = PageController(initialPage: initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToRoom(int targetIndex) {
    final rooms = RoomType.values;
    final wrapped = ((targetIndex % rooms.length) + rooms.length) % rooms.length;
    final currentIndex = context.read<GameController>().currentRoomIndex;
    final isWrap = (currentIndex == 0 && wrapped == rooms.length - 1) ||
        (currentIndex == rooms.length - 1 && wrapped == 0);

    context.read<GameController>().goToRoomIndex(wrapped);
    if (isWrap) {
      _pageController.jumpToPage(wrapped);
    } else {
      _pageController.animateToPage(
        wrapped,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _scheduleNotificationsCheck(GameController controller) {
    if (_dialogVisible) return;

    final offlineReport = controller.pendingOfflineReport;
    if (offlineReport != null) {
      _dialogVisible = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await _showOfflineReportDialog(context, offlineReport);
        controller.dismissOfflineReport();
        _dialogVisible = false;
      });
      return;
    }

    final levelUp = controller.pendingLevelUp;
    if (levelUp != null) {
      _dialogVisible = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await _showLevelUpDialog(context, levelUp);
        controller.dismissLevelUp();
        _dialogVisible = false;
      });
    }
  }

  Future<void> _showOfflineReportDialog(
    BuildContext context,
    OfflineReport report,
  ) {
    final hours = report.elapsed.inHours;
    final minutes = report.elapsed.inMinutes.remainder(60);
    final elapsedText = hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';

    String formatDelta(String label, double delta) {
      final rounded = delta.round();
      final sign = rounded >= 0 ? '+' : '';
      return '$label: $sign$rounded%';
    }

    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¡Bienvenido de vuelta!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              report.wasSleeping
                  ? 'Estuviste fuera $elapsedText mientras Chuchi dormía.'
                  : 'Estuviste fuera $elapsedText. Así cambiaron sus barras:',
            ),
            const SizedBox(height: 10),
            Text(formatDelta('Comida', report.hungerDelta)),
            Text(formatDelta('Salud', report.healthDelta)),
            Text(formatDelta('Diversión', report.funDelta)),
            Text(formatDelta('Energía', report.energyDelta)),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('¡A cuidar a Chuchi!'),
          ),
        ],
      ),
    );
  }

  Future<void> _showLevelUpDialog(
    BuildContext context,
    LevelUpNotification event,
  ) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('¡Subiste al Nivel ${event.newLevel}!'),
        content: Text(
          'Chuchi está creciendo feliz. Recibiste +${event.bonusCoins} monedas de recompensa.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('¡Genial!'),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomPage(RoomType room) {
    return switch (room) {
      RoomType.kitchen => const KitchenRoom(),
      RoomType.bathroom => const BathroomRoom(),
      RoomType.lab => const LabRoom(),
      RoomType.bedroom => const BedroomRoom(),
      RoomType.playroom => const PlayroomRoom(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    _scheduleNotificationsCheck(controller);

    final currentRoom = controller.currentRoom;
    final currentIndex = controller.currentRoomIndex;

    return Scaffold(
      body: Stack(
        children: [
          // Carrusel de habitaciones deslizable horizontalmente.
          PageView.builder(
            controller: _pageController,
            itemCount: RoomType.values.length,
            onPageChanged: controller.goToRoomIndex,
            itemBuilder: (_, index) => _buildRoomPage(RoomType.values[index]),
          ),

          // HUD superior persistente + etiqueta de habitación actual.
          SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TopStatusHud(state: controller.state),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _RoomTitlePill(room: currentRoom),
                    const SizedBox(width: 8),
                    _ChristmasTogglePill(
                      active: controller.state.christmasMode,
                      onTap: controller.toggleChristmasMode,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Flecha lateral izquierda.
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 10),
              child: _RoomArrowButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'Habitación anterior',
                onPressed: () => _navigateToRoom(currentIndex - 1),
              ),
            ),
          ),

          // Flecha lateral derecha.
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _RoomArrowButton(
                icon: Icons.chevron_right_rounded,
                tooltip: 'Siguiente habitación',
                onPressed: () => _navigateToRoom(currentIndex + 1),
              ),
            ),
          ),

          // Accesos rápidos inferiores (Tienda y Armario se activan en Fase 4).
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _QuickActionChip(
                      icon: Icons.storefront_rounded,
                      label: 'Tienda',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ShopScreen(),
                        ),
                      ),
                    ),
                    _RoomDotsIndicator(
                      count: RoomType.values.length,
                      activeIndex: currentIndex,
                    ),
                    _QuickActionChip(
                      icon: Icons.checkroom_rounded,
                      label: 'Armario',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const WardrobeScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChristmasTogglePill extends StatelessWidget {
  const _ChristmasTogglePill({
    required this.active,
    required this.onTap,
  });

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active
          ? const Color(0xFFD32F2F).withValues(alpha: 0.92)
          : Colors.white.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.ac_unit_rounded,
                size: 16,
                color: active ? Colors.white : const Color(0xFF795548),
              ),
              const SizedBox(width: 4),
              Text(
                'Navidad',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: active ? Colors.white : const Color(0xFF5D4037),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoomTitlePill extends StatelessWidget {
  const _RoomTitlePill({required this.room});

  final RoomType room;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(room.icon, size: 17, color: const Color(0xFF5D4037)),
          const SizedBox(width: 6),
          Text(
            room.title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: Color(0xFF4E342E),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomArrowButton extends StatelessWidget {
  const _RoomArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.85),
      shape: const CircleBorder(),
      elevation: 3,
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, size: 32, color: const Color(0xFF5D4037)),
        onPressed: onPressed,
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: const Color(0xFF6D4C41)),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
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

class _RoomDotsIndicator extends StatelessWidget {
  const _RoomDotsIndicator({
    required this.count,
    required this.activeIndex,
  });

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        final active = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 16 : 7,
          height: 7,
          decoration: BoxDecoration(
            color: active
                ? const Color(0xFFF078A8)
                : Colors.white.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(6),
          ),
        );
      }),
    );
  }
}
