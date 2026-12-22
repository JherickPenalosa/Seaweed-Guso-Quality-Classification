import 'package:flutter/material.dart';

import '../../app/theme.dart';

class GusoLogo extends StatelessWidget {
  const GusoLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'gUSo',
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: 'g',
              style: TextStyle(
                color: colors.heading,
                fontSize: 38,
                fontWeight: FontWeight.w800,
                letterSpacing: -2,
              ),
            ),
            TextSpan(
              text: 'US',
              style: TextStyle(
                color: colors.primary,
                fontSize: 38,
                fontWeight: FontWeight.w800,
                letterSpacing: -2,
              ),
            ),
            TextSpan(
              text: 'o',
              style: TextStyle(
                color: colors.heading,
                fontSize: 38,
                fontWeight: FontWeight.w800,
                letterSpacing: -2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
