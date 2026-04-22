import 'package:flutter/material.dart';

void main() {
  runApp(const CallScreeningApp());
}

class CallScreeningApp extends StatelessWidget {
  const CallScreeningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('Call Screening Setup'),
        ),
      ),
    );
  }
}
