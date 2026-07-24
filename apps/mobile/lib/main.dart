import 'package:flutter/material.dart';

void main() {
  runApp(const CbtMasterAiApp());
}

class CbtMasterAiApp extends StatelessWidget {
  const CbtMasterAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Text('CBT Master AI mobile application shell'),
        ),
      ),
    );
  }
}
