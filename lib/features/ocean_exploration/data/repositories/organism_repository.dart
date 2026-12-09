import 'dart:async';

import 'package:flutter/services.dart';

import '../../../scan/data/services/telemetry_logger.dart';
import '../../../scan/data/services/worms_api_service.dart';

class OceanClimateContext {
  final String location;
  final double? latitude;
  final double? longitude;
  final double? sst;
  final double? ph;
  final String? bleachingSeverity;
  final String? speciesObserved;

  OceanClimateContext({
    required this.location,
    this.latitude,
    this.longitude,
    this.sst,
    this.ph,
    this.bleachingSeverity,
    this.speciesObserved,
  });
}

class _SpeciesMetaEntry {
  final String code;
  final String speciesName;
  final String? commonName;
  final String? majorTaxa;
  final String? groupName;

  _SpeciesMetaEntry({
    required this.code,
    required this.speciesName,
    this.commonName,
    this.majorTaxa,
    this.groupName,
  });
}

typedef SpeciesMetaMap = Map<String, _SpeciesMetaEntry>;

class MarineOrganism {
  final String id;
  final String scientificName;
  final String? vernacularName;
  final String sourceDataset;
  final int? aphiaId;
  final String? family;
  final String? genus;
  final String? order;
  final String? className;
  final String? phylum;
  final double? depthMeters;
  final double? latitude;
  final double? longitude;
  final double? sst;
  final double? sss;
  final double? ph;
  final String? bleachingSeverity;
  final String? description;
  final String? geographicRegion;
  final WormsTaxonDetails? wormsLiveDetails;

  MarineOrganism({
    required this.id,
    required this.scientificName,
    this.vernacularName,
    required this.sourceDataset,
    this.aphiaId,
    this.family,
    this.genus,
    this.order,
    this.className,
    this.phylum,
    this.depthMeters,
    this.latitude,
    this.longitude,
    this.sst,
    this.sss,
    this.ph,
    this.bleachingSeverity,
    this.description,
    this.geographicRegion,
    this.wormsLiveDetails,
  });

  double get completenessRatio {
    final checks = [
      scientificName.isNotEmpty,
      aphiaId != null && aphiaId! > 0,
      family != null && family!.isNotEmpty,
      depthMeters != null,
      latitude != null && longitude != null,
      (description != null && description!.isNotEmpty) ||
          (vernacularName != null && vernacularName!.isNotEmpty),
      sst != null || ph != null,
    ];
    return checks.where((ok) => ok).length / checks.length;
  }

  MarineOrganism copyWith({
    WormsTaxonDetails? wormsLiveDetails,
    double? sst,
    double? ph,
    String? bleachingSeverity,
    String? geographicRegion,
  }) {
    return MarineOrganism(
      id: id,
      scientificName: scientificName,
      vernacularName: wormsLiveDetails?.scientificName ?? vernacularName,
      sourceDataset: sourceDataset,
      aphiaId: aphiaId ?? wormsLiveDetails?.aphiaId,
      family: wormsLiveDetails?.family ?? family,
      genus: wormsLiveDetails?.genus ?? genus,
      order: wormsLiveDetails?.order ?? order,
      className: wormsLiveDetails?.className ?? className,
      phylum: wormsLiveDetails?.phylum ?? phylum,
      depthMeters: depthMeters,
      latitude: latitude,
      longitude: longitude,
      sst: sst ?? this.sst,
      sss: sss,
      ph: ph ?? this.ph,
      bleachingSeverity: bleachingSeverity ?? this.bleachingSeverity,
      description: description,
      geographicRegion: geographicRegion ?? this.geographicRegion,
      wormsLiveDetails: wormsLiveDetails ?? this.wormsLiveDetails,
    );
  }
}

class OrganismRepository {
  final WormsApiService _wormsApi;
  final List<MarineOrganism> _organisms = [];
  final List<OceanClimateContext> _climateRecords = [];

  OrganismRepository({WormsApiService? wormsApi})
    : _wormsApi = wormsApi ?? WormsApiService();

  List<MarineOrganism> get organisms => List.unmodifiable(_organisms);
  List<OceanClimateContext> get climateRecords =>
      List.unmodifiable(_climateRecords);

  String _clean(String v) {
    var s = v.trim();
    if (s.startsWith('"') && s.endsWith('"') && s.length >= 2) {
      s = s.substring(1, s.length - 1);
    }
    return s.replaceAll('""', '"').trim();
  }

  String _detectDelim(String raw, List<String> candidates) {
    final first = raw.split(raw.contains('\r\n') ? '\r\n' : '\n').first;
    var best = candidates.first;
    var maxCount = -1;
    for (final d in candidates) {
      final cnt = d.allMatches(first).length;
      if (cnt > maxCount) {
        maxCount = cnt;
        best = d;
      }
    }
    return best;
  }

  List<List<String>> _parseRows(String raw, String delim) {
    final eol = raw.contains('\r\n') ? '\r\n' : '\n';
    final out = <List<String>>[];
    for (final line in raw.split(eol)) {
      if (line.trim().isEmpty) continue;
      final cells = <String>[];
      final buf = StringBuffer();
      var inQuotes = false;
      for (var i = 0; i < line.length; i++) {
        final ch = line[i];
        if (ch == '"') {
          if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
            buf.write('"');
            i++;
          } else {
            inQuotes = !inQuotes;
          }
        } else if (ch == delim && !inQuotes) {
          cells.add(buf.toString());
          buf.clear();
        } else {
          buf.write(ch);
        }
      }
      cells.add(buf.toString());
      out.add(cells);
    }
    return out;
  }

  Future<List<MarineOrganism>> loadAllData() async {
    _organisms.clear();
    _climateRecords.clear();

    await _loadClimate();
    final corals = await _loadCorals();
    final obis = await _loadObis();
    final meta = await _loadSpeciesMeta();
    final rov = await _loadRov(meta);

    final merged = [...corals, ...obis, ...rov].map(_attachClimate).toList();
    _organisms.addAll(merged);
    return _organisms;
  }

  MarineOrganism _attachClimate(MarineOrganism org) {
    if (_climateRecords.isEmpty) return org;

    final byRegion = org.geographicRegion != null
        ? _climateRecords.cast<OceanClimateContext?>().firstWhere(
            (c) =>
                c != null &&
                c.location.isNotEmpty &&
                org.geographicRegion!.toLowerCase().contains(
                  c.location.toLowerCase(),
                ),
            orElse: () => null,
          )
        : null;

    final match =
        byRegion ??
        _climateRecords.cast<OceanClimateContext?>().firstWhere(
          (c) =>
              c != null &&
              c.speciesObserved != null &&
              c.speciesObserved!.toLowerCase().contains(
                org.scientificName.toLowerCase(),
              ),
          orElse: () => null,
        );

    if (match == null) return org;
    return org.copyWith(
      sst: org.sst ?? match.sst,
      ph: match.ph,
      bleachingSeverity: match.bleachingSeverity,
      geographicRegion: org.geographicRegion ?? match.location,
    );
  }

  Future<void> _loadClimate() async {
    const path = 'assets/data/realistic_ocean_climate_dataset.csv';
    final sw = Stopwatch()..start();
    try {
      final raw = await rootBundle.loadString(path);
      final rows = _parseRows(raw, _detectDelim(raw, [',', '|', '\t', ';']));
      if (rows.isEmpty) return;

      final h = rows.first.map((e) => _clean(e).toLowerCase()).toList();
      int col(List<String> names) {
        for (final n in names) {
          final i = h.indexOf(n.toLowerCase());
          if (i >= 0) return i;
        }
        return -1;
      }

      final iLoc = col(['location', 'region', 'ocean_region']);
      final iLat = col(['latitude', 'lat']);
      final iLon = col(['longitude', 'lon', 'lng']);
      final iSst = col(['sst', 'sea_surface_temperature', 'temperature']);
      final iPh = col(['ph', 'ocean_ph']);
      final iBleach = col([
        'bleaching_severity',
        'bleaching',
        'coral_bleaching',
      ]);
      final iSpec = col(['species_observed', 'species', 'scientific_name']);

      for (var r = 1; r < rows.length; r++) {
        final row = rows[r];
        String at(int i) => (i >= 0 && i < row.length) ? _clean(row[i]) : '';
        _climateRecords.add(
          OceanClimateContext(
            location: at(iLoc),
            latitude: double.tryParse(at(iLat)),
            longitude: double.tryParse(at(iLon)),
            sst: double.tryParse(at(iSst)),
            ph: double.tryParse(at(iPh)),
            bleachingSeverity: at(iBleach).isEmpty ? null : at(iBleach),
            speciesObserved: at(iSpec).isEmpty ? null : at(iSpec),
          ),
        );
      }

      sw.stop();
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'parse_ocean_climate',
          source: 'ocean_climate_csv',
          durationMs: sw.elapsedMilliseconds,
          success: true,
          recordCount: _climateRecords.length,
        ),
      );
    } catch (_) {
      sw.stop();
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'parse_ocean_climate',
          source: 'ocean_climate_csv',
          durationMs: sw.elapsedMilliseconds,
          success: false,
          recordCount: 0,
        ),
      );
    }
  }

  Future<List<MarineOrganism>> _loadCorals() async {
    const path = 'assets/data/coral_scleractinia_embeddings.csv';
    const tag = 'coral_scleractinia_csv';
    final sw = Stopwatch()..start();
    try {
      final raw = await rootBundle.loadString(path);
      final rows = _parseRows(raw, _detectDelim(raw, [',', '|', '\t', ';']));
      if (rows.isEmpty) return [];

      final h = rows.first.map((e) => _clean(e)).toList();
      int col(String n) => h.indexOf(n);

      final iSp = col('species');
      final iGen = col('genus');
      final iFam = col('family');
      final iAphia = col('worms_aphia_id');
      final iLow = col('depth_lower_m');
      final iUp = col('depth_upper_m');
      final iGeo = col('geographic_region');
      final iTxt = col('text');

      final list = <MarineOrganism>[];
      for (var r = 1; r < rows.length; r++) {
        final row = rows[r];
        String at(int i) => (i >= 0 && i < row.length) ? _clean(row[i]) : '';
        final sp = at(iSp);
        if (sp.isEmpty) continue;

        final dLow = double.tryParse(at(iLow));
        final dUp = double.tryParse(at(iUp));
        final depth = (dLow != null && dUp != null)
            ? (dLow + dUp) / 2.0
            : (dLow ?? dUp);

        list.add(
          MarineOrganism(
            id: 'coral_$r',
            scientificName: sp,
            sourceDataset: tag,
            aphiaId: int.tryParse(at(iAphia)),
            family: at(iFam).isEmpty ? null : at(iFam),
            genus: at(iGen).isEmpty ? null : at(iGen),
            depthMeters: depth,
            geographicRegion: at(iGeo).isEmpty ? null : at(iGeo),
            description: at(iTxt).isEmpty ? null : at(iTxt),
          ),
        );
      }

      sw.stop();
      final comp = list.isEmpty
          ? 0.0
          : list.map((e) => e.completenessRatio).reduce((a, b) => a + b) /
                list.length;
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'parse_coral_embeddings',
          source: tag,
          durationMs: sw.elapsedMilliseconds,
          success: true,
          recordCount: list.length,
          completenessRatio: comp,
        ),
      );
      return list;
    } catch (_) {
      sw.stop();
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'parse_coral_embeddings',
          source: tag,
          durationMs: sw.elapsedMilliseconds,
          success: false,
          recordCount: 0,
        ),
      );
      return [];
    }
  }

  Future<List<MarineOrganism>> _loadObis() async {
    const path = 'assets/data/Occurrence.tsv';
    const tag = 'obis_occurrence_tsv';
    final sw = Stopwatch()..start();
    try {
      final raw = await rootBundle.loadString(path);
      final rows = _parseRows(raw, _detectDelim(raw, ['\t', '|', ',']));
      if (rows.isEmpty) return [];

      final h = rows.first.map((e) => _clean(e)).toList();
      int col(String n) => h.indexOf(n);

      final iId = col('id');
      final iSci = col('scientificName');
      final iOrig = col('originalScientificName');
      final iVern = col('vernacularName');
      final iAphia = col('aphiaid');
      final iFam = col('family');
      final iGen = col('genus');
      final iOrd = col('order');
      final iCls = col('class');
      final iPhy = col('phylum');
      final iDepth = col('depth');
      final iMaxD = col('maximumDepthInMeters');
      final iLat = col('decimalLatitude');
      final iLon = col('decimalLongitude');
      final iSst = col('sst');
      final iSss = col('sss');
      final iLoc = col('locality');
      final iWater = col('waterBody');
      final iDrop = col('dropped');

      final list = <MarineOrganism>[];
      for (var r = 1; r < rows.length; r++) {
        final row = rows[r];
        if (row.every((c) => _clean(c).isEmpty)) continue;
        String at(int i) => (i >= 0 && i < row.length) ? _clean(row[i]) : '';

        final rawName = at(iSci).isNotEmpty ? at(iSci) : at(iOrig);
        final name = rawName.isNotEmpty ? rawName : 'OBIS Specimen #$r';
        final dropped = at(iDrop).toLowerCase() == 'true';
        final depth = double.tryParse(at(iDepth)) ?? double.tryParse(at(iMaxD));
        final region = at(iLoc).isNotEmpty ? at(iLoc) : at(iWater);

        final vern = at(iVern);
        final desc = dropped
            ? (vern.isNotEmpty
                  ? 'Vernacular: $vern • Flagged: dropped'
                  : 'Flagged: dropped')
            : (vern.isNotEmpty ? 'Vernacular: $vern' : null);

        list.add(
          MarineOrganism(
            id: at(iId).isNotEmpty ? at(iId) : 'obis_$r',
            scientificName: name,
            vernacularName: vern.isEmpty ? null : vern,
            sourceDataset: tag,
            aphiaId: int.tryParse(at(iAphia)),
            family: at(iFam).isEmpty ? null : at(iFam),
            genus: at(iGen).isEmpty ? null : at(iGen),
            order: at(iOrd).isEmpty ? null : at(iOrd),
            className: at(iCls).isEmpty ? null : at(iCls),
            phylum: at(iPhy).isEmpty ? null : at(iPhy),
            depthMeters: depth,
            latitude: double.tryParse(at(iLat)),
            longitude: double.tryParse(at(iLon)),
            sst: double.tryParse(at(iSst)),
            sss: double.tryParse(at(iSss)),
            geographicRegion: region.isEmpty ? null : region,
            description: desc,
          ),
        );
      }

      sw.stop();
      final comp = list.isEmpty
          ? 0.0
          : list.map((e) => e.completenessRatio).reduce((a, b) => a + b) /
                list.length;
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'parse_obis_occurrence',
          source: tag,
          durationMs: sw.elapsedMilliseconds,
          success: true,
          recordCount: list.length,
          completenessRatio: comp,
        ),
      );
      return list;
    } catch (_) {
      sw.stop();
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'parse_obis_occurrence',
          source: tag,
          durationMs: sw.elapsedMilliseconds,
          success: false,
          recordCount: 0,
        ),
      );
      return [];
    }
  }

  Future<SpeciesMetaMap> _loadSpeciesMeta() async {
    const path = 'assets/data/SpeciesMetadata.csv';
    final sw = Stopwatch()..start();
    final map = <String, _SpeciesMetaEntry>{};
    try {
      final raw = await rootBundle.loadString(path);
      final rows = _parseRows(raw, _detectDelim(raw, ['|', ',', '\t', ';']));
      if (rows.isEmpty) return map;

      final h = rows.first.map((e) => _clean(e)).toList();
      int col(String n) => h.indexOf(n);

      final iCode = col('SpeciesCode');
      final iSp = col('SpeciesName');
      final iCom = col('CommonName');
      final iTax = col('MajorTaxa');
      final iGrp = col('Group');

      for (var r = 1; r < rows.length; r++) {
        final row = rows[r];
        String at(int i) => (i >= 0 && i < row.length) ? _clean(row[i]) : '';
        final code = at(iCode);
        final sp = at(iSp);
        if (code.isEmpty || sp.isEmpty) continue;

        map[code.toLowerCase()] = _SpeciesMetaEntry(
          code: code,
          speciesName: sp,
          commonName: at(iCom).isEmpty ? null : at(iCom),
          majorTaxa: at(iTax).isEmpty ? null : at(iTax),
          groupName: at(iGrp).isEmpty ? null : at(iGrp),
        );
      }

      sw.stop();
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'parse_species_metadata',
          source: 'species_metadata_csv',
          durationMs: sw.elapsedMilliseconds,
          success: true,
          recordCount: map.length,
        ),
      );
      return map;
    } catch (_) {
      sw.stop();
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'parse_species_metadata',
          source: 'species_metadata_csv',
          durationMs: sw.elapsedMilliseconds,
          success: false,
          recordCount: 0,
        ),
      );
      return map;
    }
  }

  Future<List<MarineOrganism>> _loadRov(SpeciesMetaMap metaMap) async {
    const path = 'assets/data/ROVObservationData.csv';
    const tag = 'rov_observation_csv';
    final sw = Stopwatch()..start();
    try {
      final raw = await rootBundle.loadString(path);
      final rows = _parseRows(raw, _detectDelim(raw, ['|', ',', '\t', ';']));
      if (rows.isEmpty) return [];

      final headers = rows.first.map((e) => _clean(e)).toList();
      final lower = headers.map((e) => e.toLowerCase()).toList();
      int col(String n) => lower.indexOf(n.toLowerCase());

      final iDt = col('DateTime');
      final iDepth = col('Depth');
      final iTemp = col('Temp');
      final iSal = col('Sal');
      final iOxy = col('Oxy');
      final iBed = col('Bedform');

      const speciesStart = 8;
      final list = <MarineOrganism>[];

      for (var r = 1; r < rows.length; r++) {
        final row = rows[r];
        String at(int i) => (i >= 0 && i < row.length) ? _clean(row[i]) : '';

        final dt = at(iDt);
        final depth = double.tryParse(at(iDepth));
        final temp = double.tryParse(at(iTemp));
        final sal = double.tryParse(at(iSal));
        final oxy = at(iOxy);
        final bed = at(iBed);

        for (var c = speciesStart; c < headers.length && c < row.length; c++) {
          final cntVal = double.tryParse(_clean(row[c]));
          if (cntVal == null || cntVal <= 0) continue;

          final code = headers[c].toLowerCase();
          final meta = metaMap[code];
          final spName = meta?.speciesName ?? headers[c];
          final cntText = cntVal == cntVal.roundToDouble()
              ? cntVal.toInt().toString()
              : cntVal.toString();

          final parts = <String>[
            'ROV Count: $cntText',
            if (meta?.commonName != null) 'Common: ${meta!.commonName}',
            if (meta?.groupName != null) 'Group: ${meta!.groupName}',
            if (bed.isNotEmpty) 'Bedform: $bed',
            if (oxy.isNotEmpty) 'O2: $oxy',
            if (dt.isNotEmpty) 'Time: $dt',
          ];

          list.add(
            MarineOrganism(
              id: 'rov_${r}_${code}_$c',
              scientificName: spName,
              vernacularName: meta?.commonName,
              sourceDataset: tag,
              phylum: meta?.majorTaxa,
              depthMeters: depth,
              sst: temp,
              sss: sal,
              geographicRegion: 'ROV Survey',
              description: parts.join(' • '),
            ),
          );
        }
      }

      sw.stop();
      final comp = list.isEmpty
          ? 0.0
          : list.map((e) => e.completenessRatio).reduce((a, b) => a + b) /
                list.length;
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'parse_rov_observation',
          source: tag,
          durationMs: sw.elapsedMilliseconds,
          success: true,
          recordCount: list.length,
          completenessRatio: comp,
        ),
      );
      return list;
    } catch (_) {
      sw.stop();
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'parse_rov_observation',
          source: tag,
          durationMs: sw.elapsedMilliseconds,
          success: false,
          recordCount: 0,
        ),
      );
      return [];
    }
  }

  Future<MarineOrganism> enrichWithWorms(MarineOrganism organism) async {
    WormsTaxonDetails? details;
    if (organism.aphiaId != null && organism.aphiaId! > 0) {
      details = await _wormsApi.getRecordByAphiaId(organism.aphiaId!);
    }
    details ??= await _wormsApi.getRecordByScientificName(
      organism.scientificName,
    );

    if (details == null) return organism;
    return organism.copyWith(wormsLiveDetails: details);
  }
}
