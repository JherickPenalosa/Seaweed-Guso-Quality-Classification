import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'landing_background.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.navbar,
    required this.footer,
    required this.child,
    required this.onBack,
    this.scroll,
    this.recovery = false,
  });
  final Widget navbar, footer, child;
  final VoidCallback onBack;
  final ScrollController? scroll;
  final bool recovery;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            navbar,
            Expanded(
              child: LandingBackground(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final wide = box.maxWidth >= 1060;
                    final inset = box.maxWidth < 600 ? 16.0 : 40.0;
                    return SingleChildScrollView(
                      controller: scroll,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: wide ? 1240 : 680,
                                minHeight: box.maxHeight,
                              ),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  inset,
                                  24,
                                  inset,
                                  48,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: onBack,
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.primary,
                                        backgroundColor: AppColors.surfaceDark,
                                        side: BorderSide(
                                          color: AppColors.primary.withValues(
                                            alpha: 0.55,
                                          ),
                                        ),
                                        minimumSize: const Size(0, 44),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.arrow_back_rounded,
                                        size: 19,
                                      ),
                                      label: Text(
                                        recovery
                                            ? 'Back to login'
                                            : 'Back to Landing Page',
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Row(
                                      children: [
                                        if (wide) ...[
                                          const Expanded(
                                            child: _SampleAssessment(),
                                          ),
                                          const SizedBox(width: 52),
                                        ],
                                        Expanded(
                                          key: const ValueKey('auth-form'),
                                          child: Container(
                                            padding: EdgeInsets.all(
                                              box.maxWidth < 600 ? 18 : 32,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.surface,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppRadius.extraLarge,
                                                  ),
                                              border: Border.all(
                                                color: AppColors.primary
                                                    .withValues(alpha: 0.42),
                                              ),
                                            ),
                                            child: child,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          footer,
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SampleAssessment extends StatelessWidget {
  const _SampleAssessment();
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: const Color(0xFF10281A),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1.5,
            child: Image.asset(
              'assets/images/seaweeds/kappaphycus.png',
              fit: BoxFit.cover,
              semanticLabel: 'Guso held above the water',
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Sample assessment',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  children: [
                    Text(
                      'Fresh',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '94% confidence',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14),
                LinearProgressIndicator(
                  value: 0.94,
                  minHeight: 6,
                  borderRadius: BorderRadius.all(Radius.circular(6)),
                  color: AppColors.primary,
                  backgroundColor: Colors.white12,
                  semanticsLabel: 'Sample quality confidence',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
