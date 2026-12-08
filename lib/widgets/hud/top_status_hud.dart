import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/game_state.dart';

/// Barra superior estilo Pou con monedas, nivel animado y las 4 necesidades básicas.
class TopStatusHud extends StatelessWidget {
  const TopStatusHud({
    super.key,
    required this.state,
  });

  final GameState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.hudSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _CoinBadge(coins: state.coins),
              const SizedBox(width: 8),
              if (state.cleanliness < 40)
                const _StatusAlertPill(
                  icon: Icons.cleaning_services_rounded,
                  label: 'Sucio',
                  color: Color(0xFF8D6E63),
                )
              else if (state.isSleeping)
                const _StatusAlertPill(
                  icon: Icons.bedtime_rounded,
                  label: 'Durmiendo',
                  color: Color(0xFF5C6BC0),
                ),
              const Spacer(),
              _LevelBadge(
                level: state.level,
                experience: state.experience,
                experienceTarget: state.experienceToNextLevel,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _NeedMeter(
                  label: 'Comida',
                  icon: Icons.restaurant_rounded,
                  value: state.hunger,
                  color: AppColors.statHunger,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _NeedMeter(
                  label: 'Salud',
                  icon: Icons.favorite_rounded,
                  value: state.health,
                  color: AppColors.statHealth,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _NeedMeter(
                  label: 'Diversión',
                  icon: Icons.sentiment_very_satisfied_rounded,
                  value: state.fun,
                  color: AppColors.statFun,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _NeedMeter(
                  label: 'Energía',
                  icon: Icons.bolt_rounded,
                  value: state.energy,
                  color: AppColors.statEnergy,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusAlertPill extends StatelessWidget {
  const _StatusAlertPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _CoinBadge extends StatelessWidget {
  const _CoinBadge({required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coinGold, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.monetization_on_rounded,
              color: AppColors.coinGold, size: 20),
          const SizedBox(width: 5),
          Text(
            '$coins',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: Color(0xFF5D4037),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({
    required this.level,
    required this.experience,
    required this.experienceTarget,
  });

  final int level;
  final int experience;
  final int experienceTarget;

  @override
  Widget build(BuildContext context) {
    final targetProgress = experienceTarget > 0
        ? (experience / experienceTarget).clamp(0.0, 1.0)
        : 0.0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E5F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.xpPurple, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: AppColors.xpPurple, size: 18),
          const SizedBox(width: 4),
          Text(
            'Nv. $level',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: Color(0xFF4A148C),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 46,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: targetProgress),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (_, animatedValue, __) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: animatedValue,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFE1BEE7),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.xpPurple),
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

class _NeedMeter extends StatelessWidget {
  const _NeedMeter({
    required this.label,
    required this.icon,
    required this.value,
    required this.color,
  });

  final String label;
  final IconData icon;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isLow = value < 25;
    final activeColor = isLow ? Colors.redAccent : color;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: activeColor),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF424242),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: (value / 100.0).clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          builder: (_, animatedValue, __) {
            return Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: animatedValue,
                    minHeight: 11,
                    backgroundColor: const Color(0xFFE0E0E0),
                    valueColor: AlwaysStoppedAnimation<Color>(activeColor),
                  ),
                ),
                Text(
                  '${value.round()}%',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: animatedValue > 0.45
                        ? Colors.white
                        : const Color(0xFF424242),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
