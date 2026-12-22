import 'package:flutter/material.dart';

import '../../app/theme.dart';

class GuideLanguageSelector extends StatelessWidget {
  const GuideLanguageSelector({
    super.key,
    required this.language,
    required this.onChanged,
  });
  final String language;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final option in const ['English', 'Filipino', 'Bisaya'])
          ChoiceChip(
            showCheckmark: false,
            selected: language == option,
            label: Text(option),
            labelStyle: TextStyle(
              fontSize: 14,
              color: language == option
                  ? AppColors.background
                  : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.surfaceDark,
            side: BorderSide(
              color: language == option
                  ? AppColors.primary
                  : AppColors.borderLight,
            ),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            onSelected: (_) => onChanged(option),
          ),
      ],
    );
  }
}
