import 'package:flutter/material.dart';

class TelemetrySummaryCard extends StatelessWidget {
  final Map<String, dynamic> summary;
  final int totalOrganismsCount;

  const TelemetrySummaryCard({
    super.key,
    required this.summary,
    required this.totalOrganismsCount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF101928),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'مقاييس الأداء والربط العلمي (Telemetry)',
              style: TextStyle(
                color: Color(0xFF5EEAD4),
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _MetricChip(
                  label: 'إجمالي الكائنات المدمجة',
                  value: '$totalOrganismsCount',
                ),
                _MetricChip(
                  label: 'متوسط قراءة المحلي (ms)',
                  value: '${summary['local_parse_avg_ms'] ?? '--'}',
                ),
                _MetricChip(
                  label: 'متوسط WoRMS API (ms)',
                  value: '${summary['worms_api_avg_ms'] ?? '--'}',
                ),
                _MetricChip(
                  label: 'متوسط Cache Hit (ms)',
                  value: '${summary['worms_cache_avg_ms'] ?? '--'}',
                ),
                _MetricChip(
                  label: 'نسبة إصابة الكاش',
                  value: '${summary['cache_hit_ratio'] ?? '--'}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final String label;
  final String value;

  const _MetricChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF18263B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}