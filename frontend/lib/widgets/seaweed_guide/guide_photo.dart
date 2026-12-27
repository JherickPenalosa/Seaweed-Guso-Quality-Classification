import '../common/skeleton_box.dart';

import 'package:flutter/material.dart';

import '../../app/theme.dart';

class GuidePhoto extends StatelessWidget {
  const GuidePhoto(this.path, {super.key, this.label});

  final String path;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget placeholder(IconData icon, String text) => ColoredBox(
      color: colors.inset,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 32, color: colors.description),
                const SizedBox(height: 8),
                Text(text, style: TextStyle(color: colors.description)),
              ],
            ),
          ),
        ),
      ),
    );
    return Image.asset(
      path,
      frameBuilder: skeletonImageFrame,
      fit: BoxFit.cover,
      semanticLabel: label,
      excludeFromSemantics: label == null,
      errorBuilder: (_, _, _) =>
          placeholder(Icons.image_not_supported_outlined, 'Photo unavailable'),
    );
  }
}
