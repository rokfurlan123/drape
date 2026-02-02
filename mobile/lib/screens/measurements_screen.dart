import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/upload_service.dart';
import 'model_viewer_screen.dart';


enum UnitSystem { metric, imperial }

class MeasurementsScreen extends StatefulWidget {
  const MeasurementsScreen({super.key});

  @override
  State<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends State<MeasurementsScreen> {
  UnitSystem _units = UnitSystem.metric;
  bool _uploading = false;
  bool _loading = true;
  bool _measurementsCompleted = false;
  bool _submitting = false;
  final List<String> _imageIds = [];
  File? _selectedImage;

  final _heightController = TextEditingController();
  final _chestController = TextEditingController();
  final _waistController = TextEditingController();
  final _shoulderController = TextEditingController();
  final _sleeveController = TextEditingController();
  final _inseamController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMeasurements();
  }

  @override
  void dispose() {
    _heightController.dispose();
    _chestController.dispose();
    _waistController.dispose();
    _shoulderController.dispose();
    _sleeveController.dispose();
    _inseamController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_measurementsCompleted) {
      return _WardrobeHome(onEdit: _resetMeasurements);
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            const Text(
              'Measurements',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF102A1E),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add measurements and at least one photo to create your body model.',
              style: TextStyle(color: Color(0xFF5E6D63)),
            ),
            const SizedBox(height: 16),
            const Text(
              'Photos',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: Color(0xFFE3E8E4)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.photo_camera, size: 28, color: Color(0xFF1F8A57)),
                    const SizedBox(height: 10),
                    const Text(
                      'Add a photo',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF102A1E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Take a selfie or upload one photo.',
                      style: TextStyle(color: Color(0xFF5E6D63)),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _uploading
                                ? null
                                : () => _pickAndUpload(ImageSource.camera),
                            child: const Text('Take photo'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _uploading
                                ? null
                                : () => _pickAndUpload(ImageSource.gallery),
                            child: const Text('Upload photo'),
                          ),
                        ),
                      ],
                    ),
                    if (_selectedImage != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              _selectedImage!,
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Photo selected.',
                              style: TextStyle(color: Color(0xFF5E6D63)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  'Manual measurements',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _fillSample,
                  child: const Text('Fill demo'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _UnitToggle(units: _units, onChanged: _setUnits),
            const SizedBox(height: 12),
            _MeasurementField(
              label: 'Height',
              suffix: _units == UnitSystem.metric ? 'cm' : 'in',
              controller: _heightController,
            ),
            const SizedBox(height: 12),
            _MeasurementField(
              label: 'Chest / Bust',
              suffix: _units == UnitSystem.metric ? 'cm' : 'in',
              controller: _chestController,
            ),
            const SizedBox(height: 12),
            _MeasurementField(
              label: 'Waist',
              suffix: _units == UnitSystem.metric ? 'cm' : 'in',
              controller: _waistController,
            ),
            const SizedBox(height: 12),
            _MeasurementField(
              label: 'Shoulder width',
              suffix: _units == UnitSystem.metric ? 'cm' : 'in',
              controller: _shoulderController,
            ),
            const SizedBox(height: 12),
            _MeasurementField(
              label: 'Sleeve length',
              suffix: _units == UnitSystem.metric ? 'cm' : 'in',
              controller: _sleeveController,
            ),
            const SizedBox(height: 12),
            _MeasurementField(
              label: 'Inseam',
              suffix: _units == UnitSystem.metric ? 'cm' : 'in',
              controller: _inseamController,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitting ? null : _submitMeasurements,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: const Color(0xFF1F8A57),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Save measurements',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _setUnits(UnitSystem units) {
    setState(() => _units = units);
  }

  void _fillSample() {
    setState(() {
      _units = UnitSystem.metric;
      _heightController.text = '178';
      _chestController.text = '98';
      _waistController.text = '82';
      _shoulderController.text = '44';
      _sleeveController.text = '62';
      _inseamController.text = '80';
    });
  }

  Future<void> _loadMeasurements() async {
    final prefs = await SharedPreferences.getInstance();
    _measurementsCompleted = prefs.getBool('measurements_completed') ?? false;
    _heightController.text = _readPref(prefs, 'height_cm');
    _chestController.text = _readPref(prefs, 'chest_cm');
    _waistController.text = _readPref(prefs, 'waist_cm');
    _shoulderController.text = _readPref(prefs, 'shoulder_cm');
    _sleeveController.text = _readPref(prefs, 'sleeve_cm');
    _inseamController.text = _readPref(prefs, 'inseam_cm');
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  String _readPref(SharedPreferences prefs, String key) {
    final value = prefs.getDouble(key);
    if (value == null) return '';
    return value.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
  }

  Future<void> _resetMeasurements() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('measurements_completed', false);
    if (!mounted) return;
    setState(() {
      _measurementsCompleted = false;
    });
  }

  Future<void> _pickAndUpload(ImageSource source) async {
    if (_uploading) return;

    final picker = ImagePicker();
    try {
      if (source == ImageSource.gallery) {
        final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
        if (picked == null) return;
        final file = File(picked.path);
        if (!mounted) return;
        setState(() => _selectedImage = file);
        await _uploadFiles([file]);
        return;
      }

      final picked = await picker.pickImage(source: source, imageQuality: 85);
      if (picked == null) return;
      final file = File(picked.path);
      if (!mounted) return;
      setState(() => _selectedImage = file);
      await _uploadFiles([file]);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open picker.')),
      );
    }
  }

  Future<void> _uploadFiles(List<File> files) async {
    if (files.isEmpty) return;

    setState(() {
      _uploading = true;
    });
    _imageIds.clear();

    try {
      for (var i = 0; i < files.length; i++) {
        if (!mounted) return;
        final response = await UploadService.uploadImage(files[i]);
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data is Map && data['id'] != null) {
            _imageIds.add(data['id'].toString());
          }
          continue;
        }

        debugPrint('Upload failed (${response.statusCode}): ${response.body}');

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Upload failed.')),
        );
        return;
      }

    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Upload failed. Check backend.')),
      );
    } finally {
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  Future<void> _submitMeasurements() async {
    final height = _parseNumber(_heightController.text);
    final chest = _parseNumber(_chestController.text);
    final waist = _parseNumber(_waistController.text);
    final shoulder = _parseNumber(_shoulderController.text);
    final sleeve = _parseNumber(_sleeveController.text);
    final inseam = _parseNumber(_inseamController.text);

    if (height == null ||
        chest == null ||
        waist == null ||
        shoulder == null ||
        sleeve == null ||
        inseam == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all measurements.')),
      );
      return;
    }

    if (_imageIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload at least one photo.')),
      );
      return;
    }

    final heightCm = _toCm(height);
    final chestCm = _toCm(chest);
    final waistCm = _toCm(waist);
    final shoulderCm = _toCm(shoulder);
    final sleeveCm = _toCm(sleeve);
    final inseamCm = _toCm(inseam);

    setState(() => _submitting = true);
    final payload = {
      'heightCm': heightCm,
      'chestCm': chestCm,
      'waistCm': waistCm,
      'shoulderCm': shoulderCm,
      'sleeveCm': sleeveCm,
      'inseamCm': inseamCm,
      'imageIds': _imageIds,
    };
    debugPrint('Submitting body model request to ${UploadService.bodyModelsUri()}');
    debugPrint('Payload: $payload');
    final response = await UploadService.submitBodyModelRequest({
      ...payload,
      'imageId': _imageIds.first,
    });
    debugPrint('Body model response ${response.statusCode}: ${response.body}');

    if (!mounted) return;
    if (response.statusCode != 200) {
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to submit measurements.')),
      );
      return;
    }

    final data = jsonDecode(response.body);
    final modelPath = (data is Map && data['url'] != null)
        ? data['url'].toString()
        : '';
    final modelUrl = modelPath.isNotEmpty
        ? (modelPath.startsWith('http')
            ? modelPath
            : '${UploadService.baseUrl()}$modelPath')
        : '';

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('measurements_completed', true);
    await prefs.setDouble('height_cm', heightCm);
    await prefs.setDouble('chest_cm', chestCm);
    await prefs.setDouble('waist_cm', waistCm);
    await prefs.setDouble('shoulder_cm', shoulderCm);
    await prefs.setDouble('sleeve_cm', sleeveCm);
    await prefs.setDouble('inseam_cm', inseamCm);

    if (!mounted) return;
    setState(() {
      _measurementsCompleted = true;
      _submitting = false;
    });

    if (modelUrl.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ModelViewerScreen(modelUrl: modelUrl),
        ),
      );
    }
  }

  double? _parseNumber(String value) {
    final cleaned = value.trim().replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  double _toCm(double value) {
    return _units == UnitSystem.metric ? value : value * 2.54;
  }
}

class _UnitToggle extends StatelessWidget {
  const _UnitToggle({
    required this.units,
    required this.onChanged,
  });

  final UnitSystem units;
  final ValueChanged<UnitSystem> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<UnitSystem>(
      segments: const [
        ButtonSegment(value: UnitSystem.metric, label: Text('Metric (cm, kg)')),
        ButtonSegment(value: UnitSystem.imperial, label: Text('Imperial (in, lb)')),
      ],
      selected: {units},
      onSelectionChanged: (value) => onChanged(value.first),
    );
  }
}

class _MeasurementField extends StatelessWidget {
  const _MeasurementField({
    required this.label,
    required this.suffix,
    required this.controller,
  });

  final String label;
  final String suffix;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: '0',
            suffixText: suffix,
          ),
        ),
      ],
    );
  }
}

class _WardrobeHome extends StatelessWidget {
  const _WardrobeHome({required this.onEdit});

  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Wardrobe',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF102A1E),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Measurements saved. Wardrobe content will appear here.',
              style: TextStyle(color: Color(0xFF5E6D63)),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onEdit,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: const Color(0xFF1F8A57),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Edit measurements',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
