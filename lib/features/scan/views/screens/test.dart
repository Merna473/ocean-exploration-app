import 'package:flutter/material.dart';

import '../../../ocean_exploration/data/repositories/organism_repository.dart';

class OceanLayerItem {
  final String id;
  final String titleEn;
  final String subtitleEn;
  final String depthEn;
  final String descriptionEn;
  final double minDepth;
  final double? maxDepth;
  final List<Color> gradient;
  final Color borderColor;
  final Color badgeBgColor;
  final Color badgeTextColor;
  final Color iconCircleColor;
  final Color iconColor;
  final IconData icon;
  final Color buttonColor;

  const OceanLayerItem({
    required this.id,
    required this.titleEn,
    required this.subtitleEn,
    required this.depthEn,
    required this.descriptionEn,
    required this.minDepth,
    required this.maxDepth,
    required this.gradient,
    required this.borderColor,
    required this.badgeBgColor,
    required this.badgeTextColor,
    required this.iconCircleColor,
    required this.iconColor,
    required this.icon,
    required this.buttonColor,
  });
}

const List<OceanLayerItem> _oceanLayers = [
  OceanLayerItem(
    id: 'sunlight',
    titleEn: 'Sunlight Zone',
    subtitleEn: 'Epipelagic Zone',
    depthEn: '0 - 200 m',
    descriptionEn: 'Sunlight penetrates abundantly here, supporting most marine life and coral reefs.',
    minDepth: 0,
    maxDepth: 200,
    gradient: [Color(0xFF0E74A8), Color(0xFF0793C4)],
    borderColor: Color(0xFF28B5E8),
    badgeBgColor: Color(0xFF084B70),
    badgeTextColor: Color(0xFF7CE3FF),
    iconCircleColor: Color(0xFF1A8EC0),
    iconColor: Color(0xFFFFEB55),
    icon: Icons.wb_sunny_rounded,
    buttonColor: Color(0xFF1EF2D4),
  ),
  OceanLayerItem(
    id: 'twilight',
    titleEn: 'Twilight Zone',
    subtitleEn: 'Mesopelagic Zone',
    depthEn: '200 - 1,000 m',
    descriptionEn:
        'Faint light filters down as bioluminescent organisms begin to appear.',
    minDepth: 200,
    maxDepth: 1000,
    gradient: [Color(0xFF082E6B), Color(0xFF0C489E)],
    borderColor: Color(0xFF1D66C9),
    badgeBgColor: Color(0xFF06214E),
    badgeTextColor: Color(0xFF63A8FF),
    iconCircleColor: Color(0xFF0D3A7D),
    iconColor: Color(0xFF27C2FF),
    icon: Icons.nightlight_round,
    buttonColor: Color(0xFF1CF0D2),
  ),
  OceanLayerItem(
    id: 'midnight',
    titleEn: 'Midnight Zone',
    subtitleEn: 'Bathypelagic Zone',
    depthEn: '1,000 - 4,000 m',
    descriptionEn: 'Complete darkness, freezing temperatures, and high pressure; creatures produce their own light.',
    minDepth: 1000,
    maxDepth: 4000,
    gradient: [Color(0xFF070D3B), Color(0xFF18116B)],
    borderColor: Color(0xFF2D258F),
    badgeBgColor: Color(0xFF0F144A),
    badgeTextColor: Color(0xFF7986FF),
    iconCircleColor: Color(0xFF131852),
    iconColor: Color(0xFF42E8E0),
    icon: Icons.auto_awesome,
    buttonColor: Color(0xFF1AF0D2),
  ),
  OceanLayerItem(
    id: 'abyssal',
    titleEn: 'Abyssal Zone',
    subtitleEn: 'Abyssopelagic Zone',
    depthEn: '4,000 - 6,000 m',
    descriptionEn: 'Near-freezing waters and extreme pressure inhabited by uniquely adapted organisms.',
    minDepth: 4000,
    maxDepth: 6000,
    gradient: [Color(0xFF07111F), Color(0xFF0B192C)],
    borderColor: Color(0xFF17283D),
    badgeBgColor: Color(0xFF101F33),
    badgeTextColor: Color(0xFF7D93B0),
    iconCircleColor: Color(0xFF101E30),
    iconColor: Color(0xFF56CCF2),
    icon: Icons.water_drop_outlined,
    buttonColor: Color(0xFF18EED0),
  ),
  OceanLayerItem(
    id: 'hadal',
    titleEn: 'Hadal Zone',
    subtitleEn: 'Hadal Trench Zone',
    depthEn: '+6,000 m',
    descriptionEn: 'The deepest ocean trenches and among the most mysterious environments on Earth.',
    minDepth: 6000,
    maxDepth: null,
    gradient: [Color(0xFF060C17), Color(0xFF0A1424)],
    borderColor: Color(0xFF142236),
    badgeBgColor: Color(0xFF0E1B2E),
    badgeTextColor: Color(0xFF6B809C),
    iconCircleColor: Color(0xFF0E1A2B),
    iconColor: Color(0xFF2ED8A7),
    icon: Icons.explore_outlined,
    buttonColor: Color(0xFF18EED0),
  ),
];

class OceanLayersDesignScreen extends StatelessWidget {
  final void Function(String layerId)? onExploreLayer;
  final MarineOrganism? selectedOrganism;
  final List<MarineOrganism> organisms;

  const OceanLayersDesignScreen({
    super.key,
    this.onExploreLayer,
    this.selectedOrganism,
    this.organisms = const [],
  });

  int _countForLayer(OceanLayerItem layer) {
    if (organisms.isEmpty) return 0;
    return organisms.where((org) {
      final d = org.depthMeters;
      if (d == null) return false;
      if (layer.maxDepth == null) return d >= layer.minDepth;
      return d >= layer.minDepth && d < layer.maxDepth!;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020914),
      appBar: AppBar(
        backgroundColor: const Color(0xFF020914),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Ocean Explorer',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Select an ocean layer to start your 3D exploration',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF5D7693),
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (selectedOrganism != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0B172A),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFF1EF2D4).withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedOrganism!.wormsLiveDetails?.scientificName ??
                          selectedOrganism!.scientificName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Source: ${selectedOrganism!.sourceDataset}'
                      '${selectedOrganism!.depthMeters != null ? ' • Depth: ${selectedOrganism!.depthMeters!.toStringAsFixed(1)} m' : ''}'
                      '${selectedOrganism!.sst != null ? ' • SST: ${selectedOrganism!.sst!.toStringAsFixed(1)}°C' : ''}'
                      '${selectedOrganism!.ph != null ? ' • pH: ${selectedOrganism!.ph!.toStringAsFixed(2)}' : ''}',
                      style: const TextStyle(
                        color: Color(0xFF5EEAD4),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            for (final layer in _oceanLayers) _layerCard(context, layer),
          ],
        ),
      ),
    );
  }

  Widget _layerCard(BuildContext context, OceanLayerItem layer) {
    final matchedCount = _countForLayer(layer);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: layer.gradient,
        ),
        border: Border.all(color: layer.borderColor, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: layer.iconCircleColor,
            ),
            child: Icon(layer.icon, color: layer.iconColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            layer.titleEn,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            matchedCount > 0
                                ? '${layer.subtitleEn} • $matchedCount records'
                                : layer.subtitleEn,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: layer.badgeBgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        layer.depthEn,
                        style: TextStyle(
                          color: layer.badgeTextColor,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  layer.descriptionEn,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () => onExploreLayer?.call(layer.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: layer.buttonColor,
                      foregroundColor: const Color(0xFF041322),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 9,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Explore',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward, size: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
