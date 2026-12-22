import 'package:flutter/material.dart';

import '../../app/theme.dart';

import '../../widgets/guso_background.dart';

class AuthWordmark extends StatelessWidget {
  const AuthWordmark({super.key, this.size = 36});
  final double size;

  @override
  Widget build(BuildContext context) => Text.rich(
    const TextSpan(
      children: [
        TextSpan(text: 'g'),
        TextSpan(
          text: 'US',
          style: TextStyle(color: AppColors.primary),
        ),
        TextSpan(text: 'o'),
      ],
    ),
    semanticsLabel: 'gUSo',
    textAlign: TextAlign.center,
    style: TextStyle(
      color: Colors.white,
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
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Container(
                                padding: EdgeInsets.all(compact ? 16 : 20),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.extraLarge,
                                  ),
                                  border: Border.all(
                                    color: AppColors.primary.withValues(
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
