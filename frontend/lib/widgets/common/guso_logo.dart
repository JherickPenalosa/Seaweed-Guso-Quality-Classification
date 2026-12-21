import 'package:flutter/material.dart';

import '../../app/theme.dart';

class GusoLogo extends StatelessWidget {
  const GusoLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'gUSo',
      child: RichText(
        text: const TextSpan(
          children: [
            TextSpan(
              text: 'g',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 38,
                fontWeight: FontWeight.w800,
                letterSpacing: -2,
              ),
            ),
            TextSpan(
              text: 'US',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 38,
                fontWeight: FontWeight.w800,
                letterSpacing: -2,
              ),
            ),
            TextSpan(
              text: 'o',
              style: TextStyle(
                color: AppColors.textPrimary,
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
