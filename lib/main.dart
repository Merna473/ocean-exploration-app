import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_application_1/features/scan/views/screens/main_navigation_screen.dart';

// سيرفر محلي بيقدّم ملفات الكرة (index.html والـ texture...) من assets/global
final InAppLocalhostServer localhostServer =
    InAppLocalhostServer(documentRoot: 'assets/global', port: 8080);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!localhostServer.isRunning()) {
    await localhostServer.start();
  }
  runApp(const OceanIntelligenceApp());
}

class OceanIntelligenceApp extends StatelessWidget {
  const OceanIntelligenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NEREA - Ocean Intelligence',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A1128),
        primaryColor: const Color(0xFF001F54),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4EE2EC),
          brightness: Brightness.dark,
        ),
      ),
      // نقطة البداية للمشروع
      home: const MainNavigationScreen(),
    );
  }
}