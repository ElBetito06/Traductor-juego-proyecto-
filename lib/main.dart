import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/sandbox/screens/sandbox_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mi App',
      theme: AppTheme.light,
      home: const SandboxScreen(),
    );
  }
}
