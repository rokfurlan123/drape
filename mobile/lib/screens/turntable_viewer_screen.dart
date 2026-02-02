import 'dart:async';

import 'package:flutter/material.dart';

class TurntableViewerScreen extends StatefulWidget {
  const TurntableViewerScreen({
    super.key,
    required this.frames,
  });

  final List<String> frames;

  @override
  State<TurntableViewerScreen> createState() => _TurntableViewerScreenState();
}

class _TurntableViewerScreenState extends State<TurntableViewerScreen> {
  Timer? _timer;
  int _index = 0;
  bool _playing = true;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      if (!_playing || widget.frames.isEmpty) return;
      setState(() => _index = (_index + 1) % widget.frames.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    final frames = widget.frames;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Body Preview'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => setState(() => _playing = !_playing),
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
          ),
        ],
      ),
      body: Center(
        child: frames.isEmpty
            ? const Text('No frames returned.')
            : AspectRatio(
                aspectRatio: 1,
                child: Image.network(
                  frames[_index],
                  fit: BoxFit.contain,
                ),
              ),
      ),
    );
  }
}
