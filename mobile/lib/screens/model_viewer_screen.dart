import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

class ModelViewerScreen extends StatelessWidget {
  const ModelViewerScreen({
    super.key,
    required this.modelUrl,
  });

  final String modelUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('3D Preview'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          ModelViewer(
            src: modelUrl,
            alt: 'DrapeForm preview',
            autoRotate: true,
            cameraControls: true,
            backgroundColor: const Color(0xFFF7F8F7),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE3E8E4)),
              ),
              child: const Text(
                'Model generated from your measurements.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF5E6D63)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
