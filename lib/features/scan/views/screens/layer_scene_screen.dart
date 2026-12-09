import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' as vm;

import 'package:flutter_application_1/core/telemetry/telemetry_logger.dart';

import '../../../ocean_exploration/data/repositories/organism_repository.dart'
    as real_data;

const Color _kAmber = Color(0xFF67E8F9);
const Color _kBg = Color(0xFF06121F);
const Color _kMetal = Color(0xFF35506B);
const Color _kMetalLight = Color(0xFFA9C4DA);
const Color _kWater = Color(0xFF0B4A78);
const Color _kButton = Color(0xFF0D2236);
const String _kMono = 'monospace';

class _Zone {
  final String id;
  final String nameEn;
  final String range;
  const _Zone(this.id, this.nameEn, this.range);
}

const List<_Zone> _zones = [
  _Zone('sunlight', 'Sunlight Zone', '0–200 m'),
  _Zone('twilight', 'Twilight Zone', '200–1,000 m'),
  _Zone('midnight', 'Midnight Zone', '1,000–4,000 m'),
  _Zone('abyssal', 'Abyssal Zone', '4,000–6,000 m'),
  _Zone('hadal', 'Hadal Zone', '+6,000 m'),
];

class _SceneCardData {
  final String id;
  final String nameAr;
  final String scientificName;
  final String depth;
  final String description;
  final String dataSource;

  const _SceneCardData({
    required this.id,
    required this.nameAr,
    required this.scientificName,
    required this.depth,
    required this.description,
    required this.dataSource,
  });
}

double _clampD(double v, double lo, double hi) {
  if (v < lo) return lo;
  if (v > hi) return hi;
  return v;
}

class _GaugePainter extends CustomPainter {
  final double t;
  const _GaugePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height * 0.9);
    final double r = size.width * 0.4;
    final Rect rect = Rect.fromCircle(center: center, radius: r);

    final Paint base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..color = _kMetal;
    final Paint active = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..color = _kAmber;

    canvas.drawArc(rect, math.pi, math.pi, false, base);
    canvas.drawArc(rect, math.pi, math.pi * t, false, active);

    final double a = math.pi + math.pi * t;
    final Offset tip = center + Offset(math.cos(a), math.sin(a)) * (r - 10);
    canvas.drawLine(
      center,
      tip,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 8, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) => old.t != t;
}

class _GlassPainter extends CustomPainter {
  const _GlassPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width / 2 - 34,
    );
    canvas.drawArc(
      rect,
      math.pi * 1.05,
      math.pi * 0.28,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withOpacity(0.25),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class LayerSceneScreen extends StatefulWidget {
  final String layerId;

  const LayerSceneScreen({super.key, this.layerId = 'twilight'});

  @override
  State<LayerSceneScreen> createState() => _LayerSceneScreenState();
}

class _LayerSceneScreenState extends State<LayerSceneScreen> {
  final Map<String, List<String>> _models = {};
  final real_data.OrganismRepository _realRepo = real_data.OrganismRepository();
  List<real_data.MarineOrganism> _realOrganisms = const [];

  late String _zone = widget.layerId;
  String? _modelPath;
  _SceneCardData? _currentOrganism;
  Scene? _scene;
  bool _loading = true;
  String _error = '';
  int _token = 0;

  bool _showInfoCard = false;

  double _yaw = 0.6;
  double _pitch = 0.15;
  double _dist = 3.0;
  double _baseDist = 3.0;
  double _lastT = 0.0;
  bool _autoRotate = true;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      await Scene.initializeStaticResources();
      _realOrganisms = await _realRepo.loadAllData();

      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      for (final p in manifest.listAssets()) {
        if (!p.startsWith('assets/models/')) continue;
        if (!p.toLowerCase().endsWith('.glb')) continue;
        final parts = p.split('/');
        if (parts.length < 4) continue;
        _models.putIfAbsent(parts[2], () => <String>[]).add(p);
      }
      for (final l in _models.values) {
        l.sort();
      }
      if (!mounted) return;
      await _selectZone(_zone);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Initialization error: $e';
      });
    }
  }

  real_data.MarineOrganism? _findRealMatch(String modelPrettyName) {
    if (_realOrganisms.isEmpty) return null;
    final q = modelPrettyName.toLowerCase().trim();
    if (q.isEmpty) return null;

    for (final org in _realOrganisms) {
      final sci = org.scientificName.toLowerCase().trim();
      if (sci == q || sci.contains(q) || q.contains(sci)) {
        return org;
      }
    }
    return null;
  }

  String _buildRealDescription(
    real_data.MarineOrganism realOrg,
    String fallbackDescription,
  ) {
    final live = realOrg.wormsLiveDetails;
    final parts = <String>[];

    final taxonomy = <String>[
      if ((live?.phylum ?? realOrg.phylum)?.isNotEmpty == true)
        'Phylum: ${live?.phylum ?? realOrg.phylum}',
      if ((live?.className ?? realOrg.className)?.isNotEmpty == true)
        'Class: ${live?.className ?? realOrg.className}',
      if ((live?.order ?? realOrg.order)?.isNotEmpty == true)
        'Order: ${live?.order ?? realOrg.order}',
      if ((live?.family ?? realOrg.family)?.isNotEmpty == true)
        'Family: ${live?.family ?? realOrg.family}',
      if ((live?.genus ?? realOrg.genus)?.isNotEmpty == true)
        'Genus: ${live?.genus ?? realOrg.genus}',
    ];
    if (taxonomy.isNotEmpty) {
      parts.add(taxonomy.join(' • '));
    }

    final env = <String>[
      if (realOrg.geographicRegion?.isNotEmpty == true)
        'Region: ${realOrg.geographicRegion}',
      if (realOrg.sst != null) 'SST: ${realOrg.sst!.toStringAsFixed(1)}°C',
      if (realOrg.sss != null) 'SSS: ${realOrg.sss!.toStringAsFixed(1)} PSU',
      if (realOrg.ph != null) 'pH: ${realOrg.ph!.toStringAsFixed(2)}',
      if (realOrg.bleachingSeverity?.isNotEmpty == true)
        'Bleaching: ${realOrg.bleachingSeverity}',
      if ((live?.aphiaId ?? realOrg.aphiaId) != null)
        'AphiaID: ${live?.aphiaId ?? realOrg.aphiaId}',
    ];
    if (env.isNotEmpty) {
      parts.add(env.join(' • '));
    }

    if (realOrg.description?.isNotEmpty == true) {
      parts.add(realOrg.description!);
    } else if (fallbackDescription.isNotEmpty) {
      parts.add(fallbackDescription);
    }

    return parts.join('\n');
  }

  _SceneCardData _buildSceneCardData({
    required String path,
    required _Zone activeZone,
    real_data.MarineOrganism? realOrg,
  }) {
    final pretty = _prettyName(path);
    if (realOrg == null) {
      return _SceneCardData(
        id: path.split('/').last,
        nameAr: pretty,
        scientificName: pretty,
        depth: activeZone.range,
        description:
            'Observed in ${activeZone.nameEn} (${activeZone.range}). Select a matched specimen for dataset telemetry.',
        dataSource: '3d_asset_layer',
      );
    }

    final resolvedScientific =
        realOrg.wormsLiveDetails?.scientificName.isNotEmpty == true
        ? realOrg.wormsLiveDetails!.scientificName
        : realOrg.scientificName;

    final resolvedDepth = realOrg.depthMeters != null
        ? '${realOrg.depthMeters!.toStringAsFixed(1)} m'
        : activeZone.range;

    return _SceneCardData(
      id: realOrg.id,
      nameAr: realOrg.vernacularName?.isNotEmpty == true
          ? realOrg.vernacularName!
          : resolvedScientific,
      scientificName: resolvedScientific,
      depth: resolvedDepth,
      description: _buildRealDescription(
        realOrg,
        'Dataset: ${realOrg.sourceDataset} • Zone: ${activeZone.nameEn} (${activeZone.range})',
      ),
      dataSource:
          '${realOrg.sourceDataset}'
          '${realOrg.wormsLiveDetails != null ? ' + WoRMS' : ''}',
    );
  }

  Future<void> _selectZone(String zone) async {
    final List<String> list = _models[zone] ?? <String>[];
    if (list.isEmpty) {
      _token++;
      setState(() {
        _zone = zone;
        _modelPath = null;
        _currentOrganism = null;
        _scene = null;
        _loading = false;
        _error = '';
      });
      return;
    }
    setState(() {
      _zone = zone;
    });
    await _loadModel(list.first);
  }

  Future<void> _loadModel(String path) async {
    final int token = ++_token;
    final _Zone activeZone = _zones.firstWhere(
      (z) => z.id == _zone,
      orElse: () => _zones[1],
    );

    final real_data.MarineOrganism? matchedReal = _findRealMatch(
      _prettyName(path),
    );

    final _SceneCardData initialOrg = _buildSceneCardData(
      path: path,
      activeZone: activeZone,
      realOrg: matchedReal,
    );

    TelemetryLogger.log(
      eventName: 'organism_selected',
      zone: activeZone.id,
      organismId: initialOrg.id.isNotEmpty
          ? initialOrg.id
          : path.split('/').last,
      dataSource: initialOrg.dataSource,
    );

    setState(() {
      _modelPath = path;
      _currentOrganism = initialOrg;
      _loading = true;
      _error = '';
      _scene = null;
    });

    if (matchedReal != null) {
      _realRepo.enrichWithWorms(matchedReal).then((enrichedReal) {
        if (!mounted || token != _token || _modelPath != path) return;
        setState(() {
          _currentOrganism = _buildSceneCardData(
            path: path,
            activeZone: activeZone,
            realOrg: enrichedReal,
          );
        });
      });
    }

    try {
      final Node node = await Node.fromGlbAsset(path);
      if (token != _token) return;
      _normalize(node);
      final Scene scene = Scene();
      scene.add(node);
      if (!mounted) return;
      setState(() {
        _scene = scene;
        _loading = false;
        _yaw = 0.6;
        _pitch = 0.15;
        _dist = 3.0;
      });
    } catch (e) {
      if (!mounted || token != _token) return;
      setState(() {
        _loading = false;
        _error = 'Failed to load ${_prettyName(path)}\n$e';
      });
    }
  }

  void _step(List<String> list, int delta) {
    if (list.length < 2) return;
    final int i = _modelPath == null ? 0 : list.indexOf(_modelPath!);
    final int next = ((i < 0 ? 0 : i) + delta) % list.length;
    _loadModel(list[next < 0 ? next + list.length : next]);
  }

  void _normalize(Node node) {
    try {
      final dynamic b = node.combinedLocalBounds;
      if (b != null) {
        final vm.Vector3 mn = b.min as vm.Vector3;
        final vm.Vector3 mx = b.max as vm.Vector3;
        final vm.Vector3 center = (mn + mx) * 0.5;
        final double radius = (mx - mn).length / 2;
        if (radius > 0 && radius.isFinite) {
          final double s = 1.0 / radius;
          node.localTransform = vm.Matrix4.identity()
            ..scale(s, s, s)
            ..translate(-center.x, -center.y, -center.z);
          return;
        }
      }
    } catch (_) {}
    node.localTransform = vm.Matrix4.identity();
  }

  String _prettyName(String path) {
    final String file = path.split('/').last;
    String base = file;
    if (base.toLowerCase().endsWith('.glb')) {
      base = base.substring(0, base.length - 4);
    }
    final String s = base.replaceAll('_', ' ').trim();
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  double _seconds(dynamic elapsed) {
    if (elapsed is Duration) return elapsed.inMicroseconds / 1000000.0;
    if (elapsed is num) return elapsed.toDouble();
    return 0.0;
  }

  PerspectiveCamera _buildCamera(dynamic elapsed) {
    final double t = _seconds(elapsed);
    final double dt = _clampD(t - _lastT, 0.0, 0.1);
    _lastT = t;
    if (_autoRotate && !_dragging) {
      _yaw = _yaw + dt * 0.4;
    }
    final double cp = math.cos(_pitch);
    final double x = _dist * cp * math.sin(_yaw);
    final double y = _dist * math.sin(_pitch);
    final double z = _dist * cp * math.cos(_yaw);
    return PerspectiveCamera(
      position: vm.Vector3(x, y, z),
      target: vm.Vector3.zero(),
    );
  }

  Widget _viewport() {
    if (_error.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _error,
            style: const TextStyle(color: Colors.redAccent, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: _kAmber),
      );
    }
    if (_scene == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'NO ORGANISMS IN THIS LAYER YET',
            style: TextStyle(
              color: _kAmber,
              fontFamily: _kMono,
              fontSize: 13,
              letterSpacing: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return SceneView(
      _scene!,
      cameraBuilder: (elapsed) => _buildCamera(elapsed),
    );
  }

  Widget _porthole(double size) {
    final double ringCenter = size / 2 - 8;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _kWater,
              border: Border.all(color: _kMetal, width: 16),
            ),
            child: ClipOval(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onScaleStart: (details) {
                  _dragging = true;
                  _baseDist = _dist;
                },
                onScaleUpdate: (details) {
                  _yaw = _yaw - details.focalPointDelta.dx * 0.01;
                  _pitch = _clampD(
                    _pitch + details.focalPointDelta.dy * 0.01,
                    -1.2,
                    1.2,
                  );
                  if (details.scale != 1.0) {
                    _dist = _clampD(_baseDist / details.scale, 1.5, 8.0);
                  }
                },
                onScaleEnd: (details) {
                  _dragging = false;
                },
                child: _viewport(),
              ),
            ),
          ),
          for (int i = 0; i < 8; i++)
            Positioned(
              left: size / 2 + ringCenter * math.cos(i * math.pi / 4) - 5,
              top: size / 2 + ringCenter * math.sin(i * math.pi / 4) - 5,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: _kMetalLight,
                ),
              ),
            ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: const _GlassPainter()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: TextStyle(
        color: _kAmber.withOpacity(0.75),
        fontFamily: _kMono,
        fontSize: 12,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _zoneButton(_Zone z) {
    final bool selected = _zone == z.id;
    return Tooltip(
      message: z.nameEn,
      child: GestureDetector(
        onTap: () => _selectZone(z.id),
        child: Container(
          width: 48,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? _kAmber : _kButton,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? _kAmber : _kMetal,
              width: 2,
            ),
          ),
          child: Text(
            z.nameEn[0],
            style: TextStyle(
              color: selected ? _kBg : _kAmber,
              fontFamily: _kMono,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepButton(String text, VoidCallback? onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _kButton,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kMetal, width: 2),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: onTap == null ? _kAmber.withOpacity(0.35) : _kAmber,
              fontFamily: _kMono,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.6,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int zoneIndex = _zones.indexWhere((z) => z.id == _zone);
    final _Zone zone = _zones[zoneIndex < 0 ? 1 : zoneIndex];
    final double gaugeT = ((zoneIndex < 0 ? 1 : zoneIndex) + 0.5) / _zones.length;
    final List<String> zoneModels = _models[_zone] ?? <String>[];
    final _SceneCardData? organism = _currentOrganism;
    final int modelIndex = _modelPath == null
        ? -1
        : zoneModels.indexOf(_modelPath!);
    final String specimenName =
        (organism?.scientificName ??
                (_modelPath != null ? _prettyName(_modelPath!) : '—'))
            .toUpperCase();
    final bool canStep = zoneModels.length > 1;

    return Localizations(
      locale: const Locale('en'),
      delegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Scaffold(
        backgroundColor: _kBg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      icon: const Icon(Icons.arrow_back, color: _kAmber),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    const Text(
                      'DIVE LOG',
                      style: TextStyle(
                        color: _kAmber,
                        fontFamily: _kMono,
                        fontSize: 16,
                        letterSpacing: 2.2,
                      ),
                    ),
                    const Spacer(),
                    if (organism != null)
                      IconButton(
                        tooltip: 'Organism Info',
                        icon: Icon(
                          _showInfoCard ? Icons.info : Icons.info_outline,
                          color: _showInfoCard ? _kAmber : Colors.white54,
                        ),
                        onPressed: () =>
                            setState(() => _showInfoCard = !_showInfoCard),
                      ),
                    IconButton(
                      tooltip: 'Auto-Rotate',
                      icon: Icon(
                        Icons.autorenew,
                        color: _autoRotate ? _kAmber : Colors.white54,
                      ),
                      onPressed: () =>
                          setState(() => _autoRotate = !_autoRotate),
                    ),
                  ],
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final double size = math.max(
                        120.0,
                        math.min(c.maxWidth, c.maxHeight),
                      );
                      return Center(child: _porthole(size));
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      width: 150,
                      height: 90,
                      child: CustomPaint(painter: _GaugePainter(gaugeT)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('DEPTH'),
                          Text(
                            (organism?.depth ?? zone.range).toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _kAmber,
                              fontFamily: _kMono,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _label('ZONE'),
                          Text(
                            zone.nameEn.split(' ').first.toUpperCase(),
                            style: const TextStyle(
                              color: _kAmber,
                              fontFamily: _kMono,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [for (final z in _zones) _zoneButton(z)],
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: _kMetal, width: 2)),
                  ),
                  padding: const EdgeInsets.only(top: 10),
                  constraints: const BoxConstraints(maxHeight: 130),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('SPECIMEN'),
                        Text(
                          specimenName,
                          style: const TextStyle(
                            color: _kAmber,
                            fontFamily: _kMono,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        _label(
                          'RANGE ${zone.range.toUpperCase()}'
                          '${modelIndex >= 0 ? '  ·  ${modelIndex + 1}/${zoneModels.length}' : ''}'
                          '  ·  DRAG TO ROTATE',
                        ),
                        if (_showInfoCard && organism != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            organism.description,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _stepButton('◀ PREV', canStep ? () => _step(zoneModels, -1) : null),
                    const SizedBox(width: 14),
                    _stepButton('NEXT ▶', canStep ? () => _step(zoneModels, 1) : null),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}