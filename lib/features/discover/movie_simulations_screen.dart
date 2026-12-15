import 'dart:async';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/material.dart';
import '../../core/theme/app_theme.dart';

class MovieSimulationsScreen extends StatefulWidget {
  const MovieSimulationsScreen({super.key});

  @override
  State<MovieSimulationsScreen> createState() => _MovieSimulationsScreenState();
}

class _MovieSimulationsScreenState extends State<MovieSimulationsScreen> {
  WebViewController? _controller;
  int _progress = 0;
  bool _hasError = false;

  bool get _supportsWebView =>
      !kIsWeb &&
      switch (defaultTargetPlatform) {
        TargetPlatform.android || TargetPlatform.iOS || TargetPlatform.macOS =>
          true,
        _ => false,
      };

  @override
  void initState() {
    super.initState();
    if (!_supportsWebView) return;

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppTheme.background)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _progress = 100);
          },
          onWebResourceError: (_) {
            if (mounted) setState(() => _hasError = true);
          },
        ),
      );
    unawaited(_loadSimulations());
  }

  Future<void> _loadSimulations() async {
    final controller = _controller;
    if (controller == null) return;

    setState(() {
      _hasError = false;
      _progress = 0;
    });
    try {
      await controller.loadFlutterAsset('assets/physics_at_the_movies.html');
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Physics at the Movies')),
    body: !_supportsWebView
        ? const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'These interactive simulations are available in the Android and iOS app.',
                textAlign: TextAlign.center,
              ),
            ),
          )
        : Stack(
            children: [
              if (_controller != null)
                WebViewWidget(controller: _controller!),
              if (_progress < 100 && !_hasError)
                Align(
                  alignment: Alignment.topCenter,
                  child: LinearProgressIndicator(
                    value: _progress == 0 ? null : _progress / 100,
                    minHeight: 2,
                    color: AppTheme.cyan,
                    backgroundColor: AppTheme.surface,
                  ),
                ),
              if (_hasError)
                ColoredBox(
                  color: AppTheme.background,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: AppTheme.cyan,
                            size: 36,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'The simulations could not be opened.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _loadSimulations,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
  );
}
