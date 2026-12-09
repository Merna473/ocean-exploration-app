import 'package:flutter/material.dart';

import '../../../ocean_exploration/data/repositories/organism_repository.dart';

class SelectedOrganismDetailsCard extends StatelessWidget {
  final MarineOrganism organism;
  final bool isEnriching;
  final VoidCallback onEnrichTap;

  const SelectedOrganismDetailsCard({
    super.key,
    required this.organism,
    required this.isEnriching,
    required this.onEnrichTap,
  });

  String _formatTaxonomy() {
    final live = organism.wormsLiveDetails;
    final parts = <String>[
      if ((live?.phylum ?? organism.phylum)?.isNotEmpty == true)
        'Phylum: ${live?.phylum ?? organism.phylum}',
      if ((live?.className ?? organism.className)?.isNotEmpty == true)
        'Class: ${live?.className ?? organism.className}',
      if ((live?.order ?? organism.order)?.isNotEmpty == true)
        'Order: ${live?.order ?? organism.order}',
      if ((live?.family ?? organism.family)?.isNotEmpty == true)
        'Family: ${live?.family ?? organism.family}',
      if ((live?.genus ?? organism.genus)?.isNotEmpty == true)
        'Genus: ${live?.genus ?? organism.genus}',
    ];
    return parts.isEmpty
        ? 'التصنيف العلمي غير متوفر في السجل المحلي'
        : parts.join(' • ');
  }

  String _formatEnvironment() {
    final items = <String>[
      if (organism.depthMeters != null)
        'العمق: ${organism.depthMeters!.toStringAsFixed(1)} m',
      if (organism.sst != null) 'SST: ${organism.sst!.toStringAsFixed(1)}°C',
      if (organism.sss != null) 'SSS: ${organism.sss!.toStringAsFixed(1)} PSU',
      if (organism.ph != null) 'pH: ${organism.ph!.toStringAsFixed(2)}',
      if (organism.bleachingSeverity?.isNotEmpty == true)
        'التبييض: ${organism.bleachingSeverity}',
      if (organism.geographicRegion?.isNotEmpty == true)
        'المنطقة: ${organism.geographicRegion}',
    ];
    return items.isEmpty
        ? 'لا توجد قياسات بيئية أو مناخية مرفقة'
        : items.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final live = organism.wormsLiveDetails;
    final displayName = live?.scientificName ?? organism.scientificName;
    final aphia = live?.aphiaId ?? organism.aphiaId;
    final statusText = live?.status;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF101928),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF5EEAD4).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'المصدر: ${organism.sourceDataset}'
                      '${aphia != null ? ' • AphiaID: $aphia' : ''}'
                      '${statusText != null && statusText.isNotEmpty ? ' • $statusText' : ''}',
                      style: const TextStyle(
                        color: Color(0xFF5EEAD4),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              isEnriching
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF5EEAD4),
                      ),
                    )
                  : ElevatedButton(
                      onPressed: onEnrichTap,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF18263B),
                        foregroundColor: const Color(0xFF5EEAD4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: Text(live != null ? 'WoRMS ✓' : 'جلب WoRMS'),
                    ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _formatTaxonomy(),
            style: const TextStyle(color: Colors.white70, fontSize: 12.5),
          ),
          const SizedBox(height: 6),
          Text(
            _formatEnvironment(),
            style: const TextStyle(color: Colors.white70, fontSize: 12.5),
          ),
          if (organism.description?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Text(
              organism.description!,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}
