import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/game_controller.dart';
import '../../widgets/minigames/minigame_result_dialog.dart';

class _MemorySymbol {
  const _MemorySymbol(this.id, this.icon, this.color, this.label);

  final String id;
  final IconData icon;
  final Color color;
  final String label;
}

class _MemoryCard {
  _MemoryCard(this.symbol);

  final _MemorySymbol symbol;
  bool isRevealed = false;
  bool isMatched = false;
}

/// Minijuego 3: Memoria de Tulipanes (empareja 8 parejas antes de que acabe el tiempo).
class TulipMemoryGame extends StatefulWidget {
  const TulipMemoryGame({super.key});

  @override
  State<TulipMemoryGame> createState() => _TulipMemoryGameState();
}

class _TulipMemoryGameState extends State<TulipMemoryGame> {
  static const List<_MemorySymbol> _symbols = [
    _MemorySymbol('tulip', Icons.local_florist_rounded, Color(0xFFF06292), 'Tulipán'),
    _MemorySymbol('heart', Icons.favorite_rounded, Color(0xFFE53935), 'Corazón'),
    _MemorySymbol('crown', Icons.workspace_premium_rounded, Color(0xFFFFB300), 'Corona'),
    _MemorySymbol('star', Icons.star_rounded, Color(0xFF8E24AA), 'Estrella'),
    _MemorySymbol('cake', Icons.cake_rounded, Color(0xFFEC407A), 'Pastel'),
    _MemorySymbol('sun', Icons.wb_sunny_rounded, Color(0xFFFB8C00), 'Sol'),
    _MemorySymbol('potion', Icons.science_rounded, Color(0xFF26A69A), 'Poción'),
    _MemorySymbol('eco', Icons.spa_rounded, Color(0xFF43A047), 'Hoja'),
  ];

  final Random _random = Random();
  late List<_MemoryCard> _cards;
  Timer? _countdownTimer;

  int? _firstIndex;
  int? _secondIndex;
  bool _isBusy = false;
  bool _isGameOver = false;
  int _secondsLeft = 60;
  int _score = 0;
  int _streak = 0;
  int _matchedPairs = 0;

  @override
  void initState() {
    super.initState();
    _setupBoard();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _setupBoard() {
    _countdownTimer?.cancel();
    final deck = <_MemoryCard>[];
    for (final s in _symbols) {
      deck.add(_MemoryCard(s));
      deck.add(_MemoryCard(s));
    }
    deck.shuffle(_random);

    _cards = deck;
    _firstIndex = null;
    _secondIndex = null;
    _isBusy = false;
    _isGameOver = false;
    _secondsLeft = 60;
    _score = 0;
    _streak = 0;
    _matchedPairs = 0;

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isGameOver) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        setState(() => _secondsLeft = 0);
        _finishGame(won: false);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  Future<void> _onTapCard(int index) async {
    if (_isBusy || _isGameOver) return;
    final card = _cards[index];
    if (card.isRevealed || card.isMatched) return;

    setState(() => card.isRevealed = true);

    if (_firstIndex == null) {
      _firstIndex = index;
      return;
    }

    _secondIndex = index;
    _isBusy = true;

    final firstCard = _cards[_firstIndex!];
    final secondCard = _cards[_secondIndex!];

    if (firstCard.symbol.id == secondCard.symbol.id) {
      _streak += 1;
      _matchedPairs += 1;
      _score += 25 + (_streak * 10);
      setState(() {
        firstCard.isMatched = true;
        secondCard.isMatched = true;
        _firstIndex = null;
        _secondIndex = null;
        _isBusy = false;
      });

      if (_matchedPairs == _symbols.length) {
        _score += _secondsLeft * 4;
        await _finishGame(won: true);
      }
    } else {
      _streak = 0;
      await Future<void>.delayed(const Duration(milliseconds: 620));
      if (!mounted) return;
      setState(() {
        firstCard.isRevealed = false;
        secondCard.isRevealed = false;
        _firstIndex = null;
        _secondIndex = null;
        _isBusy = false;
      });
    }
  }

  Future<void> _finishGame({required bool won}) async {
    if (_isGameOver) return;
    _isGameOver = true;
    _countdownTimer?.cancel();

    final coinsEarned = max(3, _score ~/ 15);
    final xpEarned = max(8, _score ~/ 10);
    context.read<GameController>().completeMinigame(
          coinsEarned: coinsEarned,
          xpEarned: xpEarned,
        );

    final playAgain = await showMinigameResultDialog(
      context,
      title: won ? '¡Memoria Perfecta!' : '¡Tiempo agotado!',
      score: _score,
      coinsEarned: coinsEarned,
      xpEarned: xpEarned,
    );

    if (!mounted) return;
    if (playAgain == true) {
      setState(_setupBoard);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      appBar: AppBar(
        title: const Text(
          'Memoria de Tulipanes',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: const Color(0xFFFFE4EC),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  _StatPill(
                    icon: Icons.timer_rounded,
                    color: _secondsLeft <= 10
                        ? Colors.redAccent
                        : const Color(0xFF5C6BC0),
                    label: '${_secondsLeft}s',
                  ),
                  const SizedBox(width: 10),
                  _StatPill(
                    icon: Icons.star_rounded,
                    color: const Color(0xFFF06292),
                    label: 'Puntos: $_score',
                  ),
                  const Spacer(),
                  if (_streak > 1)
                    _StatPill(
                      icon: Icons.local_fire_department_rounded,
                      color: const Color(0xFFFB8C00),
                      label: 'Racha x$_streak',
                    ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _cards.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                    ),
                    itemBuilder: (_, index) {
                      final card = _cards[index];
                      final faceUp = card.isRevealed || card.isMatched;

                      return GestureDetector(
                        onTap: () => _onTapCard(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          decoration: BoxDecoration(
                            color: card.isMatched
                                ? const Color(0xFFE8F5E9)
                                : (faceUp
                                    ? Colors.white
                                    : const Color(0xFFF8BBD0)),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: card.isMatched
                                  ? const Color(0xFF66BB6A)
                                  : (faceUp
                                      ? card.symbol.color
                                      : const Color(0xFFF06292)),
                              width: 2,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x14000000),
                                blurRadius: 5,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: faceUp
                                ? Icon(
                                    card.symbol.icon,
                                    color: card.symbol.color,
                                    size: 34,
                                  )
                                : const Icon(
                                    Icons.local_florist_rounded,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFF424242),
            ),
          ),
        ],
      ),
    );
  }
}
