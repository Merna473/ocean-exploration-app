import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/trash_game_cubit.dart';
import '../widgets/ocean_scene.dart';

const _yellow = Color(0xFFFFD60A);
const _tau = math.pi * 2;

const _rules = [
  ('🥤 🍾 🛍️  Tap trash to earn +10', Colors.white, 15.0),
  ('🐢 🐠 🐙  Avoid marine life! -5', Colors.white, 15.0),
  ('💧 Clean up to make the water clear', Colors.white70, 14.0),
  ('⏱️ You have 60 seconds', Colors.white70, 14.0),
];

const _facts = [
  'Over 8 million tons of plastic enter the ocean every year.',
  'Sea turtles often mistake plastic bags for jellyfish and eat them.',
  'A plastic bottle takes around 450 years to decompose.',
  'Cutting single-use plastic helps protect marine wildlife.',
];

class TrashGameScreen extends StatelessWidget {
  final VoidCallback? onBackToConservation;

  const TrashGameScreen({super.key, this.onBackToConservation});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TrashGameCubit(),
      child: _GameView(onBackToConservation: onBackToConservation),
    );
  }
}

class _GameView extends StatefulWidget {
  final VoidCallback? onBackToConservation;

  const _GameView({this.onBackToConservation});

  @override
  State<_GameView> createState() => _GameViewState();
}

class _GameViewState extends State<_GameView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E5C9E),
      body: BlocBuilder<TrashGameCubit, TrashGameState>(
        builder: (context, s) {
          final murk = (s.trashCount / 12).clamp(0.0, 1.0);
          return Stack(
            children: [
              Positioned.fill(child: OceanScene(t: _ctl)),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    color: const Color(0xFF6B5A2E)
                        .withValues(alpha: murk * .45),
                  ),
                ),
              ),
              if (s.status == GameStatus.playing)
                Positioned.fill(
                  child: _ItemsLayer(state: s, anim: _ctl),
                ),
              _overlay(s, murk),
            ],
          );
        },
      ),
    );
  }

  Widget _overlay(TrashGameState s, double murk) {
    switch (s.status) {
      case GameStatus.idle:
        return _dim(_StartView(best: s.best));
      case GameStatus.playing:
        return _Hud(state: s, murk: murk);
      case GameStatus.finished:
        return _dim(
          _ResultView(
            state: s,
            onBackToConservation: widget.onBackToConservation,
          ),
        );
    }
  }

  Widget _dim(Widget child) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: .35),
        child: SafeArea(child: child),
      ),
    );
  }
}

// ---------------- Moving Items ----------------
class _ItemsLayer extends StatelessWidget {
  final TrashGameState state;
  final Animation<double> anim;
  const _ItemsLayer({required this.state, required this.anim});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;
        return AnimatedBuilder(
          animation: anim,
          builder: (_, _) {
            final t = anim.value * _tau * 24;
            return Stack(
              children: [
                for (final it in state.items) _item(context, it, w, h, t),
              ],
            );
          },
        );
      },
    );
  }

  Widget _item(BuildContext ctx, GameItem it, double w, double h, double t) {
    final isTrash = it.kind == ItemKind.trash;
    final sway = (isTrash && !it.resting) ? math.sin(t + it.phase) * 10 : 0.0;
    final bob = isTrash ? 0.0 : math.sin(t * 1.3 + it.phase) * 8;

    Widget face = Text(it.emoji, style: const TextStyle(fontSize: 40));
    if (!isTrash && it.dir > 0) {
      face = Transform.flip(flipX: true, child: face);
    }

    return Positioned(
      left: it.x * w - 32 + sway,
      top: it.y * h - 32 + bob,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => ctx.read<TrashGameCubit>().tapItem(it.id),
        child: Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: isTrash
              ? BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .14),
                  border: Border.all(color: Colors.white38),
                )
              : null,
          child: face,
        ),
      ),
    );
  }
}

// ---------------- HUD ----------------
class _Hud extends StatelessWidget {
  final TrashGameState state;
  final double murk;
  const _Hud({required this.state, required this.murk});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _chip('⭐ ${state.score}'),
                    _chip('🗑️ ${state.collected}'),
                    _chip('⏱️ ${state.timeLeft}', warn: state.timeLeft <= 10),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text(
                      '💧 Water Clarity',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: 1 - murk,
                          minHeight: 8,
                          backgroundColor: Colors.black26,
                          valueColor: const AlwaysStoppedAnimation(
                            Color(0xFF7CFFB2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (state.flash != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    state.flash!,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: state.flash!.startsWith('+')
                          ? Colors.greenAccent
                          : Colors.redAccent,
                      shadows: const [
                        Shadow(blurRadius: 8, color: Colors.black54),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- Start View ----------------
class _StartView extends StatelessWidget {
  final int best;
  const _StartView({required this.best});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🤿', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 8),
            const Text(
              'Ocean Cleanup Mission',
              style: TextStyle(
                color: _yellow,
                fontSize: 30,
                fontWeight: FontWeight.w900,
                shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
              ),
            ),
            const SizedBox(height: 14),
            _glass(
              child: Column(
                children: [
                  for (var i = 0; i < _rules.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    Text(
                      _rules[i].$1,
                      style: TextStyle(
                        color: _rules[i].$2,
                        fontSize: _rules[i].$3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (best > 0) ...[
              const SizedBox(height: 12),
              Text(
                '🏆 Best Score: $best',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
            const SizedBox(height: 20),
            _mainButton(
              'Start Game',
              Icons.play_arrow_rounded,
              () => context.read<TrashGameCubit>().start(),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Result View ----------------
class _ResultView extends StatelessWidget {
  final TrashGameState state;
  final VoidCallback? onBackToConservation;

  const _ResultView({
    required this.state,
    this.onBackToConservation,
  });

  @override
  Widget build(BuildContext context) {
    final fact = _facts[state.score % _facts.length];
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Time's Up!",
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Icon(
                    i < state.stars
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: _yellow,
                    size: 52,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${state.score} pts',
              style: const TextStyle(
                color: _yellow,
                fontSize: 40,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Collected ${state.collected}  •  Mistakes: ${state.mistakes}',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            Text(
              '🏆 Best Score: ${state.best}',
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            const SizedBox(height: 16),
            _glass(
              child: Column(
                children: [
                  const Text(
                    '💡 Did You Know?',
                    style: TextStyle(
                      color: _yellow,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    fact,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _mainButton(
              'Play Again',
              Icons.replay_rounded,
              () => context.read<TrashGameCubit>().start(),
            ),
            if (onBackToConservation != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: onBackToConservation,
                icon: const Icon(
                  Icons.volunteer_activism_rounded,
                  color: Colors.cyanAccent,
                ),
                label: const Text(
                  'Back to Ocean Care',
                  style: TextStyle(
                    color: Colors.cyanAccent,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------- Helpers ----------------
Widget _mainButton(String label, IconData icon, VoidCallback onTap) {
  return ElevatedButton.icon(
    onPressed: onTap,
    icon: Icon(icon),
    label: Text(
      label,
      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
    ),
    style: ElevatedButton.styleFrom(
      backgroundColor: _yellow,
      foregroundColor: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    ),
  );
}

Widget _glass({required Widget child}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xCC061A33),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white24),
    ),
    child: child,
  );
}

Widget _chip(String t, {bool warn = false}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: warn ? Colors.red.withValues(alpha: .8) : const Color(0xCC061A33),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white24),
    ),
    child: Text(
      t,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: 16,
      ),
    ),
  );
}