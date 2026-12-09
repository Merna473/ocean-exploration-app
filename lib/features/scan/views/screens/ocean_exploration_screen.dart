import 'package:flutter/material.dart';

import '../widgets/ocean_data_telemetry_section.dart';
import 'layer_scene_screen.dart';
import 'test.dart';

class OceanExplorationScreen extends StatelessWidget {
  final void Function(String layerId)? onExploreLayer;

  const OceanExplorationScreen({super.key, this.onExploreLayer});

  void _openTelemetrySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0A111D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: SizedBox(
                      width: 40,
                      height: 4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.all(Radius.circular(2)),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  OceanDataTelemetrySection(),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: OceanLayersDesignScreen(
        onExploreLayer:
            onExploreLayer ??
            (layerId) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LayerSceneScreen(layerId: layerId),
                ),
              );
            },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTelemetrySheet(context),
        backgroundColor: const Color(0xFF101928),
        foregroundColor: const Color(0xFF5EEAD4),
        icon: const Icon(Icons.analytics_outlined),
        label: const Text('Data & Telemetry'),
      ),
    );
  }
}
