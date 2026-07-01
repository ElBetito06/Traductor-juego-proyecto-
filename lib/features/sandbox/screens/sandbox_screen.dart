import 'package:flutter/material.dart';

class SandboxScreen extends StatelessWidget {
  const SandboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sandbox')),
      body: const Center(
        child: Text(
          'Pantalla de prueba',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
