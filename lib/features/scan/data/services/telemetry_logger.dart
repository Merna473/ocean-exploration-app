import 'dart:developer' as developer;

class TelemetryEvent {
  final String operation;
  final String
  source; // e.g., 'coral_csv', 'obis_tsv', 'worms_api', 'worms_cache'
  final int durationMs;
  final bool success;
  final int recordCount;
  final double? completenessRatio;
  final String mode; // 'Online' or 'Offline'
  final DateTime timestamp;

  TelemetryEvent({
    required this.operation,
    required this.source,
    required this.durationMs,
    required this.success,
    this.recordCount = 1,
    this.completenessRatio,
    String? mode,
    DateTime? timestamp,
  }) : mode =
           mode ?? (source == 'worms_api' && !success ? 'Offline' : 'Online'),
       timestamp = timestamp ?? DateTime.now();

  /// تصنيف موحد للمسار لتسهيل التحليل في ocean_product_analysis.ipynb
  String get normalizedPath {
    if (source == 'worms_cache') return 'Cache Hit';
    if (source.endsWith('_csv') || source.endsWith('_tsv')) {
      return 'Local Dataset (7,045)';
    }
    if (source == 'worms_api') {
      return success ? 'WoRMS API (Dio)' : 'Offline Fallback';
    }
    if (mode.toLowerCase() == 'offline') return 'Offline Fallback';
    return source;
  }

  /// سطر واحد بصيغة CSV متوافق مع telemetry_logs.csv
  String toCsvRow() {
    final safeOperation = operation.replaceAll(',', ';');
    return '$normalizedPath,$mode,$durationMs,$success,$recordCount,$safeOperation';
  }

  Map<String, dynamic> toJson() => {
    'operation': operation,
    'source': source,
    'duration_ms': durationMs,
    'success': success,
    'record_count': recordCount,
    'mode': mode,
    'normalized_path': normalizedPath,
    if (completenessRatio != null)
      'completeness_ratio': completenessRatio!.toStringAsFixed(3),
    'timestamp': timestamp.toIso8601String(),
  };
}

class TelemetryLogger {
  TelemetryLogger._internal();
  static final TelemetryLogger instance = TelemetryLogger._internal();

  final List<TelemetryEvent> _events = [];

  List<TelemetryEvent> get events => List.unmodifiable(_events);

  void log(TelemetryEvent event) {
    _events.add(event);

    developer.log(
      '[TELEMETRY] ${event.operation} | source=${event.source} | '
      'path=${event.normalizedPath} | mode=${event.mode} | '
      'time=${event.durationMs}ms | records=${event.recordCount} | '
      'success=${event.success}'
      '${event.completenessRatio != null ? " | completeness=${(event.completenessRatio! * 100).toStringAsFixed(1)}%" : ""}',
      name: 'OceanExplorationTelemetry',
    );

    developer.log(
      'TELEMETRY_CSV,${event.toCsvRow()}',
      name: 'TelemetryCsvExport',
    );

    // طباعة مباشرة في الـ Terminal عشان تظهر بوضوح أثناء تشغيل flutter run
    // ignore: avoid_print
    print('TELEMETRY_CSV,${event.toCsvRow()}');
  }

  void clear() => _events.clear();

  /// يطبع جدول CSV كاملاً في الـ Console لنسخه وحفظه في analytics_and_charts/telemetry_logs.csv
  void dumpCsvToConsole() {
    developer.log('=== START TELEMETRY CSV ===', name: 'TelemetryCsvExport');
    developer.log(
      'path,mode,latency_ms,hit,records,operation',
      name: 'TelemetryCsvExport',
    );
    // ignore: avoid_print
    print('=== START TELEMETRY CSV ===');
    // ignore: avoid_print
    print('path,mode,latency_ms,hit,records,operation');

    for (final event in _events) {
      developer.log(event.toCsvRow(), name: 'TelemetryCsvExport');
      // ignore: avoid_print
      print(event.toCsvRow());
    }

    developer.log('=== END TELEMETRY CSV ===', name: 'TelemetryCsvExport');
    // ignore: avoid_print
    print('=== END TELEMETRY CSV ===');
  }

  /// ملخص إحصائي جاهز للعرض في شاشة التشخيص أو التصدير للورقة البحثية
  Map<String, dynamic> generateSummaryReport() {
    if (_events.isEmpty) return {'total_events': 0};

    final apiEvents = _events.where((e) => e.source == 'worms_api').toList();
    final cacheEvents = _events
        .where((e) => e.source == 'worms_cache')
        .toList();
    final localEvents = _events
        .where((e) => e.source.endsWith('_csv') || e.source.endsWith('_tsv'))
        .toList();

    double avgLatency(List<TelemetryEvent> list) => list.isEmpty
        ? 0.0
        : list.map((e) => e.durationMs).reduce((a, b) => a + b) / list.length;

    return {
      'total_events': _events.length,
      'local_parse_avg_ms': avgLatency(localEvents).toStringAsFixed(2),
      'worms_api_avg_ms': avgLatency(apiEvents).toStringAsFixed(2),
      'worms_cache_avg_ms': avgLatency(cacheEvents).toStringAsFixed(2),
      'cache_hit_ratio': (apiEvents.length + cacheEvents.length) == 0
          ? '0%'
          : '${((cacheEvents.length / (apiEvents.length + cacheEvents.length)) * 100).toStringAsFixed(1)}%',
    };
  }
}
