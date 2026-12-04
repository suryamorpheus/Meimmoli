import 'package:flutter/material.dart';
import 'text_reader_screen.dart';
import 'object_detection_screen.dart';
import 'color_currency_screen.dart';

void main() {
  runApp(const MeimmoliApp());
}

class MeimmoliApp extends StatelessWidget {
  const MeimmoliApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meimmoli',
      themeMode: ThemeMode.system,
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'மெய்ம்மொழி (Meimmoli)',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildAccessibleButton(
              context: context,
              icon: Icons.text_fields,
              label: 'உரையை வாசி (Text Reader)',
              semanticHint: 'கேமரா மூலம் எழுத்துக்களை வாசிக்க அழுத்தவும்',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TextReaderScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            _buildAccessibleButton(
              context: context,
              icon: Icons.camera_alt,
              label: 'பொருளை அடையாளம் காண் (Object Detection)',
              semanticHint: 'சுற்றியுள்ள பொருட்களை கண்டறிய அழுத்தவும்',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ObjectDetectionScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            _buildAccessibleButton(
              context: context,
              icon: Icons.color_lens,
              label: 'நிறம் மற்றும் பணம் (Color & Currency)',
              semanticHint: 'நிறங்கள் மற்றும் ரூபாய் நோட்டுகளை அறிய அழுத்தவும்',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ColorCurrencyScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccessibleButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String semanticHint,
    required VoidCallback onPressed,
  }) {
    return Semantics(
      button: true,
      hint: semanticHint,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 32),
        label: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
