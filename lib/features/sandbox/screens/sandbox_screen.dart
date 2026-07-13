import 'package:flutter/material.dart';

import '../../home/widgets/home_background.dart';
import '../../home/widgets/home_menu.dart';
import '../../home/widgets/home_title.dart';

class SandboxScreen extends StatelessWidget {
  const SandboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sandbox')),
      body: Stack(
        children: [const HomeBackground(), const HomeTitle(), const HomeMenu()],
      ),
    );
  }
}
