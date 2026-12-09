import 'package:flutter/material.dart';

import 'conservation_screen.dart';
import 'globe_screen.dart';
import 'layer_scene_screen.dart';
import 'ocean_exploration_screen.dart';
import 'trash_game_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final void Function(String layerId)? onExploreLayer;

  const MainNavigationScreen({super.key, this.onExploreLayer});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  void _goToTab(int index) {
    if (index >= 0 && index < _screens.length) {
      setState(() => _currentIndex = index);
    }
  }

  @override
  void initState() {
    super.initState();
    _screens = <Widget>[
      widget.onExploreLayer != null
          ? OceanExplorationScreen(onExploreLayer: widget.onExploreLayer)
          : const OceanExplorationScreen(),
      GlobeScreen(
        onExplore: (place) {
          debugPrint('Explore from globe: ${place['name']}');
          _goToTab(0);
        },
      ),
      ConservationScreen(
        onStartMission: () => _goToTab(3),
        onExploreLayers: () => _goToTab(0),
      ),
      TrashGameScreen(
        onBackToConservation: () => _goToTab(2),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020914),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _goToTab,
        backgroundColor: const Color(0xFF021124),
        selectedItemColor: Colors.cyanAccent,
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.layers_rounded),
            label: 'Ocean Layers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.public_rounded),
            label: 'Globe',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.volunteer_activism_rounded),
            label: 'Conservation',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_esports_rounded),
            label: 'Trash Game',
          ),
        ],
      ),
    );
  }
}