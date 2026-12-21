import 'package:flutter/material.dart';

/// Uses the space available beside the sidebar, including on narrow windows.
class PageContent extends StatelessWidget {
  const PageContent({super.key, required this.child, this.minHeight = 0});

  final Widget child;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, bounds) {
        final width = bounds.maxWidth;
        final inset = width < 768
            ? 20.0
            : width < 1200
            ? 36.0
            : 64.0;
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 1440, minHeight: minHeight),
            child: Padding(
              padding: EdgeInsets.fromLTRB(inset, 32, inset, 56),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
