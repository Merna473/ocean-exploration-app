import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../ocean_exploration/data/repositories/organism_repository.dart';
import '../../view_model/ocean_exploration_cubit.dart';
import 'selected_organism_details_card.dart';
import 'telemetry_summary_card.dart';

class OceanDataTelemetrySection extends StatefulWidget {
  const OceanDataTelemetrySection({super.key});

  @override
  State<OceanDataTelemetrySection> createState() =>
      _OceanDataTelemetrySectionState();
}

class _OceanDataTelemetrySectionState extends State<OceanDataTelemetrySection> {
  int _visibleLimit = 15;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OceanExplorationCubit(OrganismRepository())..initialize(),
      child: BlocBuilder<OceanExplorationCubit, OceanExplorationState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFF5EEAD4)),
              ),
            );
          }

          if (state.errorMessage != null) {
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                state.errorMessage!,
                style: const TextStyle(color: Colors.redAccent),
              ),
            );
          }

          final visibleOrganisms =
              state.filteredOrganisms.take(_visibleLimit).toList();
          final hasMore = state.filteredOrganisms.length > visibleOrganisms.length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TelemetrySummaryCard(
                summary: state.telemetrySummary,
                totalOrganismsCount: state.filteredOrganisms.length,
              ),
              const SizedBox(height: 10),
              if (state.selectedOrganism != null) ...[
                SelectedOrganismDetailsCard(
                  organism: state.selectedOrganism!,
                  isEnriching: state.isEnriching,
                  onEnrichTap: () => context
                      .read<OceanExplorationCubit>()
                      .selectAndEnrichOrganism(state.selectedOrganism!),
                ),
                const SizedBox(height: 12),
              ],
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChipItem(
                      label: 'الكل (${state.allOrganisms.length})',
                      selected: state.activeFilter == OrganismSourceFilter.all,
                      onTap: () => context
                          .read<OceanExplorationCubit>()
                          .setSourceFilter(OrganismSourceFilter.all),
                    ),
                    const SizedBox(width: 8),
                    _FilterChipItem(
                      label: 'الشعاب المرجانية',
                      selected:
                          state.activeFilter == OrganismSourceFilter.corals,
                      onTap: () => context
                          .read<OceanExplorationCubit>()
                          .setSourceFilter(OrganismSourceFilter.corals),
                    ),
                    const SizedBox(width: 8),
                    _FilterChipItem(
                      label: 'OBIS',
                      selected: state.activeFilter == OrganismSourceFilter.obis,
                      onTap: () => context
                          .read<OceanExplorationCubit>()
                          .setSourceFilter(OrganismSourceFilter.obis),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ...visibleOrganisms.map((org) {
                final isSelected = state.selectedOrganism?.id == org.id;
                final isEnrichingThis = isSelected && state.isEnriching;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF101928),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF5EEAD4)
                          : Colors.white12,
                    ),
                  ),
                  child: ListTile(
                    dense: true,
                    onTap: () => context
                        .read<OceanExplorationCubit>()
                        .selectAndEnrichOrganism(org),
                    title: Text(
                      org.scientificName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${org.sourceDataset}'
                      '${org.depthMeters != null ? ' • ${org.depthMeters!.toStringAsFixed(1)}m' : ''}'
                      '${org.sst != null ? ' • SST ${org.sst}°C' : ''}',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    trailing: isEnrichingThis
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF5EEAD4),
                            ),
                          )
                        : TextButton(
                            onPressed: () => context
                                .read<OceanExplorationCubit>()
                                .selectAndEnrichOrganism(org),
                            child: Text(
                              org.wormsLiveDetails != null
                                  ? 'WoRMS ✓'
                                  : 'WoRMS',
                              style: const TextStyle(color: Color(0xFF5EEAD4)),
                            ),
                          ),
                  ),
                );
              }),
              if (hasMore)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _visibleLimit += 15;
                    });
                  },
                  child: Text(
                    'عرض المزيد (المعروض ${visibleOrganisms.length} من ${state.filteredOrganisms.length})',
                    style: const TextStyle(color: Color(0xFF5EEAD4)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? const Color(0xFF07111E) : Colors.white70,
          fontWeight: FontWeight.w600,
        ),
      ),
      selected: selected,
      selectedColor: const Color(0xFF5EEAD4),
      backgroundColor: const Color(0xFF18263B),
      side: BorderSide.none,
      onSelected: (_) => onTap(),
    );
  }
}