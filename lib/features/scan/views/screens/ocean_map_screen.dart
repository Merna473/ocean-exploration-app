import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MapPoint {
  final String id;
  final String category;
  final String subType;
  final String name;
  final String description;
  final double lat;
  final double lng;
  final String depth;
  final String status;

  const MapPoint({
    required this.id,
    required this.category,
    required this.subType,
    required this.name,
    required this.description,
    required this.lat,
    required this.lng,
    required this.depth,
    required this.status,
  });

  factory MapPoint.fromJson(Map<String, dynamic> json) {
    return MapPoint(
      id: json['id'] ?? '',
      category: json['category'] ?? '',
      subType: json['subType'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      depth: json['depth'] ?? '',
      status: json['status'] ?? '',
    );
  }
}

class OceanMapScreen extends StatefulWidget {
  const OceanMapScreen({super.key});

  @override
  State<OceanMapScreen> createState() => _OceanMapScreenState();
}

class _OceanMapScreenState extends State<OceanMapScreen> {
  late final WebViewController _controller;
  List<MapPoint> _allPoints = [];
  List<MapPoint> _filteredPoints = [];
  String _selectedCategory = 'all';
  MapPoint? _activePoint;
  bool _isLoading = true;

  final Map<String, String> _categories = {
    'all': 'الكل',
    'tracking': 'السفن والغواصات',
    'shipwrecks': 'حطام السفن',
    'volcanoes': 'البراكين والخنادق',
    'pollution': 'التلوث البيئي',
    'reserves': 'المحميات',
  };

  @override
  void initState() {
    super.initState();
    _loadMapData();
  }

  Future<void> _loadMapData() async {
    try {
      final String jsonString =
          await rootBundle.loadString('assets/data/map_points.json');
      final List<dynamic> list = jsonDecode(jsonString);
      final points = list.map((e) => MapPoint.fromJson(e)).toList();
      
      setState(() {
        _allPoints = points;
        _filteredPoints = points;
      });

      _initWebView();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF010812))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
            _updateMarkersOnGlobe(_filteredPoints);
          },
        ),
      )
      ..loadHtmlString(_getGlobeHtml());
  }

  void _updateMarkersOnGlobe(List<MapPoint> points) {
    final pointsJson = jsonEncode(points.map((p) => {
      'name': p.name,
      'lat': p.lat,
      'lng': p.lng,
      'category': p.category,
      'id': p.id,
    }).toList());
    
    _controller.runJavaScript('updateMarkers($pointsJson);');
  }

  void _filterCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _activePoint = null;
      if (category == 'all') {
        _filteredPoints = _allPoints;
      } else {
        _filteredPoints = _allPoints.where((p) => p.category == category).toList();
      }
    });
    _updateMarkersOnGlobe(_filteredPoints);
  }

  String _getGlobeHtml() {
    return '''
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="utf-8">
        <script src="https://unpkg.com/three@0.160.0/build/three.min.js"></script>
        <script src="https://unpkg.com/three-globe@2.31.0/dist/three-globe.min.js"></script>
        <style>
          body { margin: 0; background-color: #010812; overflow: hidden; }
          #globeViz { width: 100vw; height: 100vh; }
        </style>
      </head>
      <body>
        <div id="globeViz"></div>
        <script>
          const Globe = ThreeGlobe()
            .globeImageUrl('https://cdn.jsdelivr.net/npm/three-globe/example/img/earth-blue-marble.jpg')
            .bumpImageUrl('https://cdn.jsdelivr.net/npm/three-globe/example/img/earth-topology.png');

          const renderer = new THREE.WebGLRenderer({ antialias: true });
          renderer.setSize(window.innerWidth, window.innerHeight);
          document.getElementById('globeViz').appendChild(renderer.domElement);

          const scene = new THREE.Scene();
          scene.add(Globe);
          scene.add(new THREE.AmbientLight(0xffffff, 1.2));

          const camera = new THREE.PerspectiveCamera(60, window.innerWidth / window.innerHeight, 0.1, 1000);
          camera.position.z = 300;

          function animate() {
            Globe.rotation.y += 0.001;
            renderer.render(scene, camera);
            requestAnimationFrame(animate);
          }
          animate();

          function updateMarkers(points) {
            const gData = points.map(p => ({
              lat: p.lat,
              lng: p.lng,
              size: 1.5,
              color: p.category === 'tracking' ? '#00ffff' : (p.category === 'shipwrecks' ? '#ffcc00' : '#ff4444'),
              name: p.name,
              id: p.id
            }));
            Globe.htmlElementsData(gData)
                 .htmlElement(d => {
                   const el = document.createElement('div');
                   el.innerHTML = '📍';
                   el.style.fontSize = '20px';
                   el.style.cursor = 'pointer';
                   el.onclick = () => {
                     // إرسال حدث لتطبيق الـ Flutter عند الضغط
                     window.location.href = 'flutter://marker?id=' + d.id;
                   };
                   return el;
                 });
          }
        </script>
      </body>
      </html>
    ''';
  }

  @override
  Widget build(BuildContext context) {
    return Localizations(
      locale: const Locale('en'),
      delegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      child: Scaffold(
        backgroundColor: const Color(0xFF010812),
        appBar: AppBar(
          title: const Text(
            'خريطة المحيطات ثلاثية الأبعاد (3D Globe)',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          backgroundColor: const Color(0xFF021124),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(color: Colors.cyanAccent),
              ),

            // شريط الفلاتر الذكية بالأعلى
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _categories.entries.map((entry) {
                    final isSelected = _selectedCategory == entry.key;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(entry.value),
                        selected: isSelected,
                        onSelected: (_) => _filterCategory(entry.key),
                        selectedColor: Colors.cyanAccent,
                        backgroundColor: const Color(0xFF0A192F),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? const Color(0xFF010812)
                              : Colors.white70,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? Colors.cyanAccent
                              : Colors.white24,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}