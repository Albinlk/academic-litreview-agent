import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'design/stitch_tokens.dart';
import 'screens/home.dart';

void main() {
  runApp(const ProviderScope(child: AcademicResearchAgentApp()));
}

class AcademicResearchAgentApp extends StatelessWidget {
  const AcademicResearchAgentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AcademicResearchAgent',
      debugShowCheckedModeBanner: false,
      theme: StitchTokens.theme(),
      home: const HomeScreen(),
    );
  }
}
