import 'package:material_ui/material_ui.dart';

class MarineFriend {
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;
  final double health; // 0..1

  const MarineFriend({
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.health,
  });
}