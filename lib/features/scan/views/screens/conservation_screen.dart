import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/marine_friend_model.dart';
import '../../view_model/conservation_cubit.dart';

const _yellow = Color(0xFFFFD60A);
const _navy = Color(0xFF0B3A7A);

const _impacts = [
  (
    n: '1',
    color: Color(0xFF2D8CFF),
    title: 'Waste enters the sea',
    desc: '8M+ tons of plastic reach the ocean every year.',
    icon: Icons.delete_outline_rounded,
  ),
  (
    n: '2',
    color: Color(0xFFFF9F1C),
    title: 'Marine life is harmed',
    desc: 'Turtles & fish swallow or get tangled in plastic.',
    icon: Icons.warning_amber_rounded,
  ),
  (
    n: '3',
    color: Color(0xFF2ECC71),
    title: 'It reaches our food',
    desc: 'Microplastics re-enter the food chain.',
    icon: Icons.restaurant_rounded,
  ),
];

const _helpItems = [
  (
    Icons.cleaning_services_rounded,
    'Join Beach Cleanups',
    Color(0xFF2D8CFF),
    true,
  ),
  (
    Icons.volunteer_activism_rounded,
    'Donate',
    Color(0xFFFF6B6B),
    false,
  ),
  (
    Icons.recycling_rounded,
    'Cut Single-Use Plastic',
    Color(0xFF2ECC71),
    false,
  ),
  (
    Icons.share_rounded,
    'Spread Awareness',
    Color(0xFFFF9F1C),
    false,
  ),
];

class ConservationScreen extends StatelessWidget {
  final VoidCallback? onStartMission;
  final VoidCallback? onExploreLayers;

  const ConservationScreen({
    super.key,
    this.onStartMission,
    this.onExploreLayers,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ConservationCubit(),
      child: _ConservationView(
        onStartMission: onStartMission,
        onExploreLayers: onExploreLayers,
      ),
    );
  }
}

class _ConservationView extends StatelessWidget {
  final VoidCallback? onStartMission;
  final VoidCallback? onExploreLayers;

  const _ConservationView({
    this.onStartMission,
    this.onExploreLayers,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020B1A),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/ocean_care_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(),
                  const SizedBox(height: 55),
                  _impactSection(),
                  const SizedBox(height: 28),
                  _missionBanner(),
                  const SizedBox(height: 24),
                  _sectionTitle('How You Can Help'),
                  _helpGrid(context),
                  const SizedBox(height: 24),
                  _sectionTitle('Adopt a Marine Friend'),
                  _adoptList(),
                  const SizedBox(height: 18),
                  _cta(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _missionBanner() {
    return _glassBox(
      border: _yellow,
      padding: const EdgeInsets.all(14),
      onTap: onStartMission,
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: _yellow.withValues(alpha: 0.18),
            child: const Icon(Icons.sports_esports_rounded, color: _yellow),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Turn Awareness Into Action',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Start a 60s ocean cleanup mission to protect marine habitats.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_rounded, color: _yellow),
        ],
      ),
    );
  }

  Widget _header() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'The Secret of',
          style: TextStyle(
            color: Colors.white,
            fontSize: 36,
            height: 1.05,
            fontWeight: FontWeight.w900,
            shadows: [Shadow(blurRadius: 10, color: Colors.black54)],
          ),
        ),
        const Text(
          'Ocean Care',
          style: TextStyle(
            color: _yellow,
            fontSize: 42,
            height: 1.05,
            fontWeight: FontWeight.w900,
            shadows: [Shadow(blurRadius: 10, color: Colors.black54)],
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 200,
          height: 4,
          decoration: BoxDecoration(
            color: _yellow,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 14),
        const SizedBox(
          width: 230,
          child: Text(
            'Small actions on land protect the hidden world beneath the waves.',
            style: TextStyle(color: Colors.white, fontSize: 14.5, height: 1.3),
          ),
        ),
      ],
    );
  }

  Widget _impactSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Spacer(flex: 7),
        Expanded(
          flex: 12,
          child: Column(
            children: [
              for (var i = 0; i < _impacts.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _glassBox(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: _impacts[i].color,
                        child: Text(
                          _impacts[i].n,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _impacts[i].title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _impacts[i].desc,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(_impacts[i].icon, color: _impacts[i].color, size: 28),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _helpGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        for (final item in _helpItems)
          _glassBox(
            border: item.$3,
            padding: const EdgeInsets.all(14),
            onTap: () {
              if (item.$4 && onStartMission != null) {
                onStartMission!();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${item.$2} — coming soon in the mission hub'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(item.$1, color: item.$3, size: 30),
                Text(
                  item.$2,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _adoptList() {
    return BlocBuilder<ConservationCubit, ConservationState>(
      builder: (context, state) {
        return Column(
          children: [
            for (final MarineFriend f in state.friends) ...[
              _adoptCard(context, f, state.adopted.contains(f.name)),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }

  Widget _adoptCard(BuildContext context, MarineFriend f, bool adopted) {
    return _glassBox(
      border: f.color,
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: f.color.withValues(alpha: .2),
                child: Icon(f.icon, color: f.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      adopted ? 'Adopted ✓ — tracking health' : f.subtitle,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () =>
                    context.read<ConservationCubit>().toggleAdopt(f.name),
                style: ElevatedButton.styleFrom(
                  backgroundColor: adopted ? Colors.white24 : _yellow,
                  foregroundColor: adopted ? Colors.white : Colors.black,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(adopted ? 'Adopted' : 'Adopt'),
              ),
            ],
          ),
          if (adopted)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  const Text(
                    'Health',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: f.health,
                        minHeight: 8,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation(f.color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${(f.health * 100).round()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _cta() {
    return InkWell(
      borderRadius: BorderRadius.circular(40),
      onTap: onExploreLayers,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF3FF),
          borderRadius: BorderRadius.circular(40),
        ),
        child: const Row(
          children: [
            Icon(Icons.public, color: _navy, size: 38),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explore ocean habitats & layers in',
                    style: TextStyle(
                      color: _navy,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Ocean Layers',
                    style: TextStyle(
                      color: _navy,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            CircleAvatar(
              radius: 16,
              backgroundColor: _navy,
              child: Icon(Icons.arrow_forward, color: Colors.white, size: 18),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glassBox({
    required Widget child,
    Color border = Colors.white24,
    EdgeInsets padding = const EdgeInsets.all(12),
    VoidCallback? onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: const Color(0xAA061A33),
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: border.withValues(alpha: .4),
                  width: 1.2,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}