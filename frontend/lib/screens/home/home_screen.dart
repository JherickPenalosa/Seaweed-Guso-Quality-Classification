import 'package:flutter/material.dart';

import '../../widgets/layout/main_layout.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.initialPath});
  final String? initialPath;

  @override
  Widget build(BuildContext context) {
    return MainLayout(initialPath: initialPath);
  }
}
