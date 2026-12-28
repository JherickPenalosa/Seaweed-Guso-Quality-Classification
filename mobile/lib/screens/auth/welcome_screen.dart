import 'package:mobile/widgets/loading_skeleton.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../widgets/guso_background.dart';
import 'auth_widgets.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onLogin,
    required this.onRegister,
  });
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GusoBackground(
        light: context.authLight,
        child: LayoutBuilder(
          builder: (context, bounds) {
            final compact = bounds.maxHeight < 650;
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: bounds.maxHeight),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 460),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AuthWordmark(size: 44),
                        SizedBox(height: compact ? 16 : 28),
                        Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              AppRadius.extraLarge,
                            ),
                            boxShadow: context.authLight ? authShadow : null,
                          ),
                          child: Image.asset(
                            'assets/images/seaweeds/kappaphycus.png',
                            frameBuilder: photoFrame,
                            height: (bounds.maxHeight * .28).clamp(
                              120.0,
                              260.0,
                            ),
                            fit: BoxFit.cover,
                            semanticLabel: 'Fresh guso seaweed',
                            errorBuilder: (_, _, _) => const SizedBox(
                              height: 120,
                              child: Center(child: Text('Photo unavailable')),
                            ),
                          ),
                        ),
                        SizedBox(height: compact ? 20 : 32),
                        Text(
                          'Know your guso.\nCheck its quality.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: compact ? 28 : 34,
                            height: 1.12,
                            letterSpacing: -.8,
                            fontWeight: FontWeight.w700,
                            color: context.authInk,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Take or upload a photo to check the quality of your guso and save your results.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.45,
                            color: context.authMuted,
                          ),
                        ),
                        SizedBox(height: compact ? 24 : 36),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 52),
                            foregroundColor: context.authLight
                                ? Colors.white
                                : AppColors.background,
                            backgroundColor: context.authColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadius.medium,
                              ),
                            ),
                          ),
                          onPressed: onLogin,
                          icon: const Icon(Icons.login_rounded),
                          label: const Text('Log in'),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 52),
                            foregroundColor: context.authInk,
                            side: BorderSide(
                              color: context.authLight
                                  ? context.authColors.primary
                                  : AppColors.textMuted,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadius.medium,
                              ),
                            ),
                          ),
                          onPressed: onRegister,
                          icon: const Icon(Icons.person_add_alt_1_rounded),
                          label: const Text('Create account'),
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
    );
  }
}
