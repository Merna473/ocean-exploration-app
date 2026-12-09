import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/core/telemetry/telemetry_logger.dart';

class OrganismInfo {
  final String id;
  final String zone;
  final String modelFile;
  final String nameAr;
  final String scientificName;
  final String depth;
  final String description;
  final int? aphiaId;
  final String? taxonomicClass;
  final String? family;
  final String? status;
  final String dataSource;

  const OrganismInfo({
    required this.id,
    required this.zone,
    required this.modelFile,
    required this.nameAr,
    required this.scientificName,
    required this.depth,
    required this.description,
    this.aphiaId,
    this.taxonomicClass,
    this.family,
    this.status,
    this.dataSource = 'local_json',
  });

  OrganismInfo copyWith({
    String? id,
    String? zone,
    String? modelFile,
    String? nameAr,
    String? scientificName,
    String? depth,
    String? description,
    int? aphiaId,
    String? taxonomicClass,
    String? family,
    String? status,
    String? dataSource,
  }) {
    return OrganismInfo(
      id: id ?? this.id,
      zone: zone ?? this.zone,
      modelFile: modelFile ?? this.modelFile,
      nameAr: nameAr ?? this.nameAr,
      scientificName: scientificName ?? this.scientificName,
      depth: depth ?? this.depth,
      description: description ?? this.description,
      aphiaId: aphiaId ?? this.aphiaId,
      taxonomicClass: taxonomicClass ?? this.taxonomicClass,
      family: family ?? this.family,
      status: status ?? this.status,
      dataSource: dataSource ?? this.dataSource,
    );
  }

  factory OrganismInfo.fromJson(Map<String, dynamic> json) {
    return OrganismInfo(
      id: json['id'] ?? '',
      zone: json['zone'] ?? '',
      modelFile: json['modelFile'] ?? '',
      nameAr: json['nameAr'] ?? '',
      scientificName: json['scientificName'] ?? '',
      depth: json['depth'] ?? '',
      description: json['description'] ?? '',
      aphiaId: json['aphiaId'] is int ? json['aphiaId'] : null,
      taxonomicClass: json['taxonomicClass'],
      family: json['family'],
      status: json['status'],
      dataSource: json['dataSource'] ?? 'local_json',
    );
  }
}

class OrganismRepository {
  static final Dio _wormsDio = Dio(
    BaseOptions(
      baseUrl: 'https://www.marinespecies.org/rest',
      connectTimeout: const Duration(seconds: 6),
      receiveTimeout: const Duration(seconds: 6),
    ),
  );

  static Map<String, OrganismInfo> _cache = {};
  static bool _isLoaded = false;

  static Future<void> loadFromJson() async {
    if (_isLoaded) return;
    try {
      final String rawJson =
          await rootBundle.loadString('assets/data/organisms.json');
      final List<dynamic> list = jsonDecode(rawJson);
      _cache = {
        for (final item in list)
          (item['modelFile'] as String).trim():
              OrganismInfo.fromJson(item as Map<String, dynamic>)
      };
      _isLoaded = true;
    } catch (_) {
      _isLoaded = true;
    }
  }

  static OrganismInfo getByModelPath(
    String modelPath,
    String zoneRange, {
    String zoneId = '',
  }) {
    final String fileName = modelPath.split('/').last.trim();
    if (_cache.containsKey(fileName)) {
      final cached = _cache[fileName]!;
      TelemetryLogger.log(
        eventName: 'organism_loaded',
        zone: zoneId.isNotEmpty ? zoneId : cached.zone,
        organismId: cached.id.isNotEmpty ? cached.id : fileName,
        dataSource: cached.dataSource,
      );
      return cached;
    }

    final String cleanName =
        fileName.replaceAll('.glb', '').replaceAll('_', ' ').trim();
    final String title = cleanName.isNotEmpty
        ? cleanName[0].toUpperCase() + cleanName.substring(1)
        : 'كائن بحري';

    TelemetryLogger.log(
      eventName: 'organism_loaded',
      zone: zoneId,
      organismId: fileName,
      dataSource: 'fallback',
    );

    return OrganismInfo(
      id: fileName,
      zone: zoneId,
      modelFile: fileName,
      nameAr: title,
      scientificName: title,
      depth: zoneRange,
      description:
          'كائن بحري متكيف مع ظروف الضغط العالي وانخفاض الإضاءة في أعماق المحيط ضمن نطاق ($zoneRange).',
      dataSource: 'fallback',
    );
  }

  /// جلب بيانات علمية حقيقية من WoRMS API بناءً على الاسم العلمي وتحديث الكاش
  static Future<OrganismInfo> fetchWoRMSDetails(
    OrganismInfo base, {
    required String zoneId,
  }) async {
    if (base.dataSource == 'worms_api' && base.aphiaId != null) {
      return base;
    }
    final String queryName = base.scientificName.trim();
    if (queryName.isEmpty) return base;

    final stopwatch = Stopwatch()..start();
    try {
      final response = await _wormsDio.get(
        '/AphiaRecordsByName/${Uri.encodeComponent(queryName)}',
        queryParameters: {'like': 'false', 'marine_only': 'true'},
      );
      stopwatch.stop();

      if (response.statusCode == 200 &&
          response.data is List &&
          (response.data as List).isNotEmpty) {
        final Map<String, dynamic> record =
            (response.data as List).first as Map<String, dynamic>;

        final updated = base.copyWith(
          scientificName: (record['scientificname'] ?? base.scientificName)
              .toString(),
          aphiaId: record['AphiaID'] is int ? record['AphiaID'] : null,
          taxonomicClass: record['class']?.toString(),
          family: record['family']?.toString(),
          status: record['status']?.toString(),
          dataSource: 'worms_api',
        );

        if (base.modelFile.isNotEmpty) {
          _cache[base.modelFile] = updated;
        }

        TelemetryLogger.log(
          eventName: 'worms_api_fetch',
          zone: zoneId,
          organismId: base.id.isNotEmpty ? base.id : base.modelFile,
          dataSource: 'worms_api',
          latencyMs: stopwatch.elapsedMilliseconds,
          extra: {'aphiaId': updated.aphiaId},
        );
        return updated;
      }
    } catch (e) {
      stopwatch.stop();
      TelemetryLogger.log(
        eventName: 'worms_api_fallback',
        zone: zoneId,
        organismId: base.id.isNotEmpty ? base.id : base.modelFile,
        dataSource: base.dataSource,
        latencyMs: stopwatch.elapsedMilliseconds,
        extra: {'error': e.toString()},
      );
    }
    return base;
  }
}