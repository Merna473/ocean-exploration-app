import 'package:dio/dio.dart';

import 'telemetry_logger.dart';

class WormsTaxonDetails {
  final int aphiaId;
  final String scientificName;
  final String? authority;
  final String? status;
  final String? rank;
  final String? kingdom;
  final String? phylum;
  final String? className;
  final String? order;
  final String? family;
  final String? genus;
  final bool? isMarine;
  final bool? isExtinct;

  WormsTaxonDetails({
    required this.aphiaId,
    required this.scientificName,
    this.authority,
    this.status,
    this.rank,
    this.kingdom,
    this.phylum,
    this.className,
    this.order,
    this.family,
    this.genus,
    this.isMarine,
    this.isExtinct,
  });

  factory WormsTaxonDetails.fromJson(Map<String, dynamic> json) {
    return WormsTaxonDetails(
      aphiaId: json['AphiaID'] ?? 0,
      scientificName: json['scientificname'] ?? '',
      authority: json['authority'],
      status: json['status'],
      rank: json['rank'],
      kingdom: json['kingdom'],
      phylum: json['phylum'],
      className: json['class'],
      order: json['order'],
      family: json['family'],
      genus: json['genus'],
      isMarine: json['isMarine'] == 1,
      isExtinct: json['isExtinct'] == 1,
    );
  }
}

class WormsApiService {
  final Dio _dio;
  final Map<int, WormsTaxonDetails> _idCache = {};
  final Map<String, WormsTaxonDetails> _nameCache = {};

  WormsApiService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://www.marinespecies.org/rest',
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
            ),
          );

  /// جلب التفاصيل العلمية مباشرة عبر AphiaID (الأسرع والأدق لملف coral_scleractinia)
  Future<WormsTaxonDetails?> getRecordByAphiaId(int aphiaId) async {
    final stopwatch = Stopwatch()..start();

    if (_idCache.containsKey(aphiaId)) {
      stopwatch.stop();
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'fetch_worms_by_id($aphiaId)',
          source: 'worms_cache',
          durationMs: stopwatch.elapsedMilliseconds,
          success: true,
        ),
      );
      return _idCache[aphiaId];
    }

    try {
      final response = await _dio.get('/AphiaRecordByAphiaID/$aphiaId');
      stopwatch.stop();

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final record = WormsTaxonDetails.fromJson(response.data);
        _idCache[aphiaId] = record;
        TelemetryLogger.instance.log(
          TelemetryEvent(
            operation: 'fetch_worms_by_id($aphiaId)',
            source: 'worms_api',
            durationMs: stopwatch.elapsedMilliseconds,
            success: true,
          ),
        );
        return record;
      }
    } catch (_) {
      stopwatch.stop();
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'fetch_worms_by_id($aphiaId)',
          source: 'worms_api',
          durationMs: stopwatch.elapsedMilliseconds,
          success: false,
        ),
      );
    }
    return null;
  }

  /// جلب التفاصيل بالاسم العلمي (مناسب لسجلات OBIS أو الكائنات الأخرى)
  Future<WormsTaxonDetails?> getRecordByScientificName(
    String scientificName,
  ) async {
    final cleanName = scientificName.trim();
    final stopwatch = Stopwatch()..start();

    if (_nameCache.containsKey(cleanName)) {
      stopwatch.stop();
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'fetch_worms_by_name($cleanName)',
          source: 'worms_cache',
          durationMs: stopwatch.elapsedMilliseconds,
          success: true,
        ),
      );
      return _nameCache[cleanName];
    }

    try {
      final response = await _dio.get(
        '/AphiaRecordsByName/${Uri.encodeComponent(cleanName)}',
        queryParameters: {'like': false, 'marine_only': true},
      );
      stopwatch.stop();

      if (response.statusCode == 200 &&
          response.data is List &&
          (response.data as List).isNotEmpty) {
        final firstMatch =
            (response.data as List).first as Map<String, dynamic>;
        final record = WormsTaxonDetails.fromJson(firstMatch);
        _nameCache[cleanName] = record;
        if (record.aphiaId > 0) _idCache[record.aphiaId] = record;

        TelemetryLogger.instance.log(
          TelemetryEvent(
            operation: 'fetch_worms_by_name($cleanName)',
            source: 'worms_api',
            durationMs: stopwatch.elapsedMilliseconds,
            success: true,
          ),
        );
        return record;
      }
    } catch (_) {
      stopwatch.stop();
      TelemetryLogger.instance.log(
        TelemetryEvent(
          operation: 'fetch_worms_by_name($cleanName)',
          source: 'worms_api',
          durationMs: stopwatch.elapsedMilliseconds,
          success: false,
        ),
      );
    }
    return null;
  }
}
