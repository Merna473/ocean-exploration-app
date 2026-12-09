import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class GlobeScreen extends StatefulWidget {
  /// بتتنادى لما المستخدم يدوس "Explore this depth" في صفحة التفاصيل
  final void Function(Map<String, dynamic> place)? onExplore;

  const GlobeScreen({super.key, this.onExplore});

  @override
  State<GlobeScreen> createState() => _GlobeScreenState();
}

class _GlobeScreenState extends State<GlobeScreen> {
  InAppWebViewController? _web;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: InAppWebView(
        initialUrlRequest: URLRequest(
          url: WebUri('http://localhost:8080/index.html'),
        ),
        initialSettings: InAppWebViewSettings(
          javaScriptEnabled: true,
          useHybridComposition: true,
          transparentBackground: true,
        ),
        onWebViewCreated: (controller) {
          _web = controller;
          controller.addJavaScriptHandler(
            handlerName: 'onExplore',
            callback: (args) {
              if (args.isNotEmpty && args.first is Map) {
                widget.onExplore?.call(
                  Map<String, dynamic>.from(args.first as Map),
                );
              }
              return null;
            },
          );
        },
        onConsoleMessage: (controller, message) {
          debugPrint('JS: ${message.message}');
        },
      ),
    );
  }
}
