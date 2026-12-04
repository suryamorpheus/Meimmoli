import 'package:flutter/material.dart';

voidmain() {
  runApp(const MeimmoliApp());
}

class MeimmoliApp extends StatelessWidget {
  const MeimmoliApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meimmoli',
      home: Scaffold(
        body: Center(
          child: Text('மெய்ம்மொழி'),
        ),
      ),
    );
  }
}

