import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/services/telemetry_logger.dart';
import '../../ocean_exploration/data/repositories/organism_repository.dart';

enum OrganismSourceFilter { all, corals, obis }

class OceanExplorationState {
  final bool isLoading;
  final bool isEnriching;
  final List<MarineOrganism> allOrganisms;
  final List<MarineOrganism> filteredOrganisms;
  final OrganismSourceFilter activeFilter;
  final MarineOrganism? selectedOrganism;
  final Map<String, dynamic> telemetrySummary;
  final String? errorMessage;

  const OceanExplorationState({
    this.isLoading = false,
    this.isEnriching = false,
    this.allOrganisms = const [],
    this.filteredOrganisms = const [],
    this.activeFilter = OrganismSourceFilter.all,
    this.selectedOrganism,
    this.telemetrySummary = const {},
    this.errorMessage,
  });

  OceanExplorationState copyWith({
    bool? isLoading,
    bool? isEnriching,
    List<MarineOrganism>? allOrganisms,
    List<MarineOrganism>? filteredOrganisms,
    OrganismSourceFilter? activeFilter,
    MarineOrganism? selectedOrganism,
    Map<String, dynamic>? telemetrySummary,
    String? errorMessage,
  }) {
    return OceanExplorationState(
      isLoading: isLoading ?? this.isLoading,
      isEnriching: isEnriching ?? this.isEnriching,
      allOrganisms: allOrganisms ?? this.allOrganisms,
      filteredOrganisms: filteredOrganisms ?? this.filteredOrganisms,
      activeFilter: activeFilter ?? this.activeFilter,
      selectedOrganism: selectedOrganism ?? this.selectedOrganism,
      telemetrySummary: telemetrySummary ?? this.telemetrySummary,
      errorMessage: errorMessage,
    );
  }
}

class OceanExplorationCubit extends Cubit<OceanExplorationState> {
  final OrganismRepository _repository;

  OceanExplorationCubit(this._repository)
      : super(const OceanExplorationState());

  Future<void> initialize() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final list = await _repository.loadAllData();
      emit(state.copyWith(
        isLoading: false,
        allOrganisms: list,
        filteredOrganisms: _applyFilter(list, state.activeFilter),
        selectedOrganism: list.isNotEmpty ? list.first : null,
        telemetrySummary: TelemetryLogger.instance.generateSummaryReport(),
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'تعذر تحميل حزمة البيانات: $e',
        telemetrySummary: TelemetryLogger.instance.generateSummaryReport(),
      ));
    }
  }

  void setSourceFilter(OrganismSourceFilter filter) {
    emit(state.copyWith(
      activeFilter: filter,
      filteredOrganisms: _applyFilter(state.allOrganisms, filter),
    ));
  }

  List<MarineOrganism> _applyFilter(
    List<MarineOrganism> items,
    OrganismSourceFilter filter,
  ) {
    switch (filter) {
      case OrganismSourceFilter.corals:
        return items
            .where((e) => e.sourceDataset == 'coral_scleractinia_csv')
            .toList();
      case OrganismSourceFilter.obis:
        return items
            .where((e) => e.sourceDataset == 'obis_occurrence_tsv')
            .toList();
      case OrganismSourceFilter.all:
        return items;
    }
  }

  Future<void> selectAndEnrichOrganism(MarineOrganism organism) async {
    emit(state.copyWith(
      selectedOrganism: organism,
      isEnriching: true,
    ));

    final enriched = await _repository.enrichWithWorms(organism);
    final updatedAll = state.allOrganisms
        .map((item) => item.id == enriched.id ? enriched : item)
        .toList();

    emit(state.copyWith(
      isEnriching: false,
      allOrganisms: updatedAll,
      filteredOrganisms: _applyFilter(updatedAll, state.activeFilter),
      selectedOrganism: enriched,
      telemetrySummary: TelemetryLogger.instance.generateSummaryReport(),
    ));
  }
}