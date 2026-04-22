import 'package:flutter/material.dart';
import 'src/ui/candidate_list_screen.dart';

void main() {
  runApp(const CallScreeningApp());
}

class CallScreeningApp extends StatelessWidget {
  const CallScreeningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      routes: {
        '/candidates': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments as List<String>? ??
                  const <String>[];
          return CandidateListScreen(names: args);
        },
      },
      home: const Scaffold(
        body: Center(
          child: Text('Call Screening Setup'),
        ),
      ),
    );
  }
}
