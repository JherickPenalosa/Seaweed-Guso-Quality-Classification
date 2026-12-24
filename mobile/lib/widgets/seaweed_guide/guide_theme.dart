import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../providers/settings_provider.dart';

class GuideTheme extends StatelessWidget {
  const GuideTheme({super.key, required this.builder});
  final WidgetBuilder builder;

  static final _light = AppTheme.lightTheme.copyWith(
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      prefixIconColor: AppTheme.lightTheme.colorScheme.primary,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        borderSide: const BorderSide(color: Color(0xFF91AE99)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        borderSide: BorderSide(
          color: AppTheme.lightTheme.colorScheme.primary,
          width: 1.5,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final light = context.select<SettingsProvider, bool>((s) => s.lightMode);
    return Theme(
      data: light ? _light : Theme.of(context),
      child: Builder(builder: builder),
    );
  }
}
