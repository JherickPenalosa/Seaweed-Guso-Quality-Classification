import 'package:flutter/material.dart';

class BusyIndicator extends StatelessWidget {
  const BusyIndicator({
    super.key,
    required this.semanticsLabel,
    this.color,
    this.strokeWidth = 2,
  });
  final String semanticsLabel;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return FittedBox(
        child: Icon(
          Icons.hourglass_top_rounded,
          color: color,
          semanticLabel: semanticsLabel,
        ),
      );
    }
    return CircularProgressIndicator(
      semanticsLabel: semanticsLabel,
      color: color,
      strokeWidth: strokeWidth,
    );
  }
}
