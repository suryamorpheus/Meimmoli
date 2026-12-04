import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

class ObjectDetectionScreen extends StatefulWidget {
  const ObjectDetectionScreen({super.key});

  @override
  State<ObjectDetectionScreen> createState() => _ObjectDetectionScreenState();
}

class _ObjectDetectionScreenState extends State<ObjectDetectionScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  final ImagePicker _picker = ImagePicker();
  String _detectedResult = 'பொருளை அடையாளம் காண கீழே உள்ள பட்டனை அழுத்தவும்.';
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage('ta-IN');
    await _flutterTts.setSpeechRate(0.5);
    await _speak('பொருளை அடையாளம் காணும் திரை திறக்கப்பட்டுள்ளது. படம் பிடிக்க கீழே உள்ள பட்டனை அழுத்தவும்.');
  }

  Future<void> _speak(String text) async {
    await _flutterTts.stop();
    if (text.isNotEmpty) {
      await _flutterTts.speak(text);
    }
  }

  Future<void> _captureAndDetectObject() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image == null) {
        await _speak('புகைப்படம் எடுக்கப்படவில்லை.');
        return;
      }

      setState(() {
        _isProcessing = true;
        _detectedResult = 'பொருட்கள் கண்டறியப்படுகின்றன...';
      });
      await _speak('பொருட்கள் கண்டறியப்படுகின்றன, காத்திருக்கவும்.');

      final inputImage = InputImage.fromFilePath(image.path);
      final ImageLabelerOptions options = ImageLabelerOptions(confidenceThreshold: 0.6);
      final imageLabeler = ImageLabeler(options: options);
      
      final List<ImageLabel> labels = await imageLabeler.processImage(inputImage);
      await imageLabeler.close();

      if (labels.isEmpty) {
        setState(() {
          _isProcessing = false;
          _detectedResult = 'பொருட்கள் எதுவும் தெளிவாகக் கண்டறியப்படவில்லை.';
        });
      } else {
        final String items = labels
            .map((label) => '${label.label} (${(label.confidence * 100).toStringAsFixed(0)}%)')
            .join(', ');
        setState(() {
          _isProcessing = false;
          _detectedResult = 'கண்டறியப்பட்டவை:\n$items';
        });
      }

      await _speak(_detectedResult);
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _detectedResult = 'பிழை ஏற்பட்டது: $e';
      });
      await _speak('பொருளை அடையாளம் காண்பதில் பிழை ஏற்பட்டது.');
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'பொருளை அடையாளம் காண்',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey, width: 2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _detectedResult,
                    style: const TextStyle(fontSize: 22, height: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Semantics(
              button: true,
              hint: 'கேமராவைத் திறந்து பொருளைப் படம் பிடிக்க அழுத்தவும்',
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _isProcessing ? null : _captureAndDetectObject,
                icon: const Icon(Icons.camera_alt, size: 32),
                label: Text(
                  _isProcessing ? 'செயல்படுகிறது...' : 'பொருளைப் படம் பிடி',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              button: true,
              hint: 'கண்டறியப்பட்ட தகவலை மீண்டும் கேட்க அழுத்தவும்',
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => _speak(_detectedResult),
                icon: const Icon(Icons.volume_up, size: 30),
                label: const Text(
                  'மீண்டும் சொல்',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
