import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class ColorCurrencyScreen extends StatefulWidget {
  const ColorCurrencyScreen({super.key});

  @override
  State<ColorCurrencyScreen> createState() => _ColorCurrencyScreenState();
}

class _ColorCurrencyScreenState extends State<ColorCurrencyScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  final ImagePicker _picker = ImagePicker();
  String _resultText = 'நிறம் அல்லது ரூபாய் நோட்டை அறிய கீழே உள்ள பட்டனை அழுத்தவும்.';
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage('ta-IN');
    await _flutterTts.setSpeechRate(0.5);
    await _speak('நிறம் மற்றும் பணம் கண்டறியும் திரை திறக்கப்பட்டுள்ளது. கீழே உள்ள பட்டனை அழுத்தவும்.');
  }

  Future<void> _speak(String text) async {
    await _flutterTts.stop();
    if (text.isNotEmpty) {
      await _flutterTts.speak(text);
    }
  }

  String _getColorName(int r, int g, int b) {
    if (r > 200 && g > 200 && b > 200) return 'வெள்ளை (White)';
    if (r < 60 && g < 60 && b < 60) return 'கருப்பு (Black)';
    if ((r - g).abs() < 25 && (g - b).abs() < 25) return 'சாம்பல் நிறம் (Grey)';
    if (r > 180 && g < 90 && b < 90) return 'சிவப்பு (Red)';
    if (r < 90 && g > 150 && b < 90) return 'பச்சை (Green)';
    if (r < 90 && g < 110 && b > 170) return 'நீலம் (Blue)';
    if (r > 200 && g > 180 && b < 90) return 'மஞ்சள் (Yellow)';
    if (r > 200 && g > 100 && g < 170 && b < 80) return 'ஆரஞ்சு (Orange)';
    if (r > 140 && g < 100 && b > 140) return 'ஊதா (Purple)';
    if (r > 180 && g > 120 && b > 140) return 'இளஞ்சிவப்பு (Pink)';
    if (r > 110 && g > 60 && g < 110 && b < 60) return 'பழுப்பு (Brown)';
    return 'கலவையான நிறம்';
  }

  String? _detectIndianCurrency(String text) {
    final normalized = text.replaceAll(',', '').replaceAll(' ', '');
    if (normalized.contains('2000')) return 'இரண்டாயிரம் ரூபாய் நோட்டு (₹2000)';
    if (normalized.contains('500')) return 'ஐந்நூறு ரூபாய் நோட்டு (₹500)';
    if (normalized.contains('200')) return 'இருநூறு ரூபாய் நோட்டு (₹200)';
    if (normalized.contains('100')) return 'நூறு ரூபாய் நோட்டு (₹100)';
    if (normalized.contains('50')) return 'ஐம்பது ரூபாய் நோட்டு (₹50)';
    if (normalized.contains('20')) return 'இருபது ரூபாய் நோட்டு (₹20)';
    if (normalized.contains('10')) return 'பத்து ரூபாய் நோட்டு (₹10)';
    return null;
  }

  Future<void> _detectColor() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo == null) {
        await _speak('புகைப்படம் எடுக்கப்படவில்லை.');
        return;
      }

      setState(() {
        _isProcessing = true;
        _resultText = 'நிறம் கண்டறியப்படுகிறது...';
      });
      await _speak('நிறம் கண்டறியப்படுகிறது, காத்திருக்கவும்.');

      final bytes = await File(photo.path).readAsBytes();
      final decodedImage = img.decodeImage(bytes);

      if (decodedImage == null) {
        throw Exception('படத்தைப் படிக்க முடியவில்லை');
      }

      final centerX = decodedImage.width ~/ 2;
      final centerY = decodedImage.height ~/ 2;
      int totalR = 0, totalG = 0, totalB = 0, count = 0;

      for (int dx = -10; dx <= 10; dx++) {
        for (int dy = -10; dy <= 10; dy++) {
          final x = (centerX + dx).clamp(0, decodedImage.width - 1);
          final y = (centerY + dy).clamp(0, decodedImage.height - 1);
          final pixel = decodedImage.getPixel(x, y);
          totalR += pixel.r.toInt();
          totalG += pixel.g.toInt();
          totalB += pixel.b.toInt();
          count++;
        }
      }

      final colorName = _getColorName(totalR ~/ count, totalG ~/ count, totalB ~/ count);

      setState(() {
        _isProcessing = false;
        _resultText = 'கண்டறியப்பட்ட நிறம்: $colorName';
      });
      await _speak(_resultText);
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _resultText = 'பிழை ஏற்பட்டது: $e';
      });
      await _speak('நிறத்தைக் கண்டறிவதில் பிழை ஏற்பட்டது.');
    }
  }

  Future<void> _detectCurrency() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo == null) {
        await _speak('புகைப்படம் எடுக்கப்படவில்லை.');
        return;
      }

      setState(() {
        _isProcessing = true;
        _resultText = 'ரூபாய் நோட்டு சரிபார்க்கப்படுகிறது...';
      });
      await _speak('ரூபாய் நோட்டு சரிபார்க்கப்படுகிறது, காத்திருக்கவும்.');

      final inputImage = InputImage.fromFilePath(photo.path);
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      final currency = _detectIndianCurrency(recognizedText.text);

      setState(() {
        _isProcessing = false;
        _resultText = currency ?? 'ரூபாய் நோட்டின் மதிப்பைத் தெளிவாகக் கண்டறிய முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';
      });
      await _speak(_resultText);
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _resultText = 'பிழை ஏற்பட்டது: $e';
      });
      await _speak('பணத்தைக் கண்டறிவதில் பிழை ஏற்பட்டது.');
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
          'நிறம் மற்றும் பணம்',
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
                    _resultText,
                    style: const TextStyle(fontSize: 22, height: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Semantics(
              button: true,
              hint: 'கேமரா மூலம் நிறத்தை அறிய அழுத்தவும்',
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 22),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _isProcessing ? null : _detectColor,
                icon: const Icon(Icons.color_lens, size: 32),
                label: const Text(
                  'நிறத்தைக் கண்டறி (Color)',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              button: true,
              hint: 'கேமரா மூலம் ரூபாய் நோட்டின் மதிப்பை அறிய அழுத்தவும்',
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 22),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _isProcessing ? null : _detectCurrency,
                icon: const Icon(Icons.currency_rupee, size: 32),
                label: const Text(
                  'பணத்தைக் கண்டறி (Currency)',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              button: true,
              hint: 'கண்டறியப்பட்ட தகவலை மீண்டும் கேட்க அழுத்தவும்',
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => _speak(_resultText),
                icon: const Icon(Icons.volume_up, size: 28),
                label: const Text(
                  'மீண்டும் சொல்',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
