import 'package:flutter/material.dart';

import '../../app/theme.dart';

import '../../widgets/guso_background.dart';

extension AuthAppearance on BuildContext {
  ColorScheme get authColors => Theme.of(this).colorScheme;
  bool get authLight => authColors.brightness == Brightness.light;
  Color get authInk => authLight ? authColors.onSurface : Colors.white;
  Color get authMuted =>
      authLight ? authColors.onSurfaceVariant : AppColors.textSecondary;
  Color get authErrorText =>
      authLight ? authColors.error : const Color(0xFFFFB4AB);
}

const authShadow = [
  BoxShadow(color: Color(0x17124D30), blurRadius: 24, offset: Offset(0, 8)),
];

final authLightTheme = _buildAuthTheme();

ThemeData _buildAuthTheme() {
  final theme = AppTheme.lightTheme;
  final colors = theme.colorScheme;
  final radius = BorderRadius.circular(AppRadius.medium);
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );
  return theme.copyWith(
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF7FBF8),
      prefixIconColor: colors.primary,
      suffixIconColor: colors.onSurfaceVariant,
      enabledBorder: border(const Color(0xFF91AE99)),
      focusedBorder: border(colors.primary, 1.5),
      errorBorder: border(colors.error),
      focusedErrorBorder: border(colors.error, 1.5),
      disabledBorder: border(colors.outlineVariant),
      hintStyle: TextStyle(color: colors.onSurfaceVariant),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: colors.onPrimary,
        backgroundColor: colors.primary,
        shape: RoundedRectangleBorder(borderRadius: radius),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

class AuthWordmark extends StatelessWidget {
  const AuthWordmark({super.key, this.size = 36});
  final double size;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: 'g'),
        TextSpan(
          text: 'US',
          style: TextStyle(color: context.authColors.primary),
        ),
        TextSpan(text: 'o'),
      ],
    ),
    semanticsLabel: 'gUSo',
    textAlign: TextAlign.center,
    style: TextStyle(
      color: context.authInk,
      fontSize: size,
      fontWeight: FontWeight.w700,
      letterSpacing: -size * .055,
    ),
  );
}

class AuthFormPage extends StatelessWidget {
  const AuthFormPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.child,
  });
  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 360;
    return Scaffold(
      body: GusoBackground(
        light: context.authLight,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: BackButton(onPressed: onBack),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, bounds) {
                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: bounds.maxHeight),
                      child: Center(
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 460),
                          padding: EdgeInsets.fromLTRB(
                            compact ? 16 : 24,
                            8,
                            compact ? 16 : 24,
                            32,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const AuthWordmark(size: 44),
                              const SizedBox(height: 16),
                              Text(
                                title,

                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -.6,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                subtitle,

                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: context.authMuted,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Container(
                                padding: EdgeInsets.all(compact ? 16 : 20),
                                decoration: BoxDecoration(
                                  color: context.authColors.surface,
                                  boxShadow: context.authLight
                                      ? authShadow
                                      : null,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.extraLarge,
                                  ),
                                  border: Border.all(
                                    color: context.authLight
                                        ? context.authColors.outlineVariant
                                        : context.authColors.primary.withValues(
                                            alpha: .35,
                                          ),
                                  ),
                                ),
                                child: child,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
