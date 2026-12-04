import 'package:flutter/material.dart';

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
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: Scaffold(
        body: Center(
          child: Text('மெய்ம்மொழி'),
        ),
      ),
    );
  }
}
