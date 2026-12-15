import 'package:webview_flutter/webview_flutter.dart';

import '../../core/material.dart';
import '../../models/learning_content.dart';

class ConceptVideoScreen extends StatefulWidget {
  const ConceptVideoScreen({required this.video, super.key});

  final ConceptVideo video;

  @override
  State<ConceptVideoScreen> createState() => _ConceptVideoScreenState();
}

class _ConceptVideoScreenState extends State<ConceptVideoScreen> {
  late final WebViewController _controller;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _loading = true;
                _error = null;
              });
            }
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() {
                _loading = false;
                _error =
                    'This clip could not be loaded. Check your internet and try again.';
              });
            }
          },
          onHttpError: (error) {
            if (error.request?.uri == _videoUri && mounted) {
              setState(() {
                _loading = false;
                _error = 'This clip is unavailable right now. Try again later.';
              });
            }
          },
        ),
      );
    _loadVideo();
  }

  Uri get _videoUri {
    final youtubeId = widget.video.youtubeId;
    return Uri.parse(
      youtubeId == null
          ? widget.video.url
          : 'https://www.youtube.com/embed/$youtubeId?playsinline=1',
    );
  }

  Future<void> _loadVideo() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    await _controller.loadRequest(_videoUri);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.video.title)),
    body: Column(
      children: [
        if (_loading) const LinearProgressIndicator(),
        Expanded(
          child: _error == null
              ? WebViewWidget(controller: _controller)
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off_rounded, size: 42),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _loadVideo,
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
