class TelemetryEvent {
  final String eventName;
  final String zone;
  final String organismId;
  final String dataSource; // 'worms_api', 'memory_cache', 'local_json', 'fallback'
  final int? latencyMs;
  final Map<String, dynamic> extra;
  final DateTime timestamp;

  TelemetryEvent({
    required this.eventName,
    required this.zone,
    required this.organismId,
    required this.dataSource,
    this.latencyMs,
    this.extra = const {},
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'eventName': eventName,
        'zone': zone,
        'organismId': organismId,
        'dataSource': dataSource,
        'latencyMs': latencyMs,
        'extra': extra,
      };
}

class TelemetryLogger {
  static final List<TelemetryEvent> _events = [];

  static List<TelemetryEvent> get events => List.unmodifiable(_events);

  static void log({
    required String eventName,
    required String zone,
    required String organismId,
    required String dataSource,
    int? latencyMs,
    Map<String, dynamic> extra = const {},
  }) {
    _events.add(
      TelemetryEvent(
        eventName: eventName,
        zone: zone,
        organismId: organismId,
        dataSource: dataSource,
        latencyMs: latencyMs,
        extra: extra,
      ),
    );
  }

  static void clear() => _events.clear();
}