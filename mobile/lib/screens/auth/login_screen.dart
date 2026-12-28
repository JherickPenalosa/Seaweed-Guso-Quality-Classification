import '../../widgets/common/busy_indicator.dart';

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../services/mobile_auth_service.dart';
import 'auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  final void Function(String email, String password)? onVerifyEmail;
  final VoidCallback onLoginSuccess;
  final VoidCallback onRegister;
  final VoidCallback onForgotPassword;
  final VoidCallback onBack;

  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
    this.onVerifyEmail,
    required this.onRegister,
    required this.onForgotPassword,
    required this.onBack,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _identifierController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  final MobileAuthService _authService = const MobileAuthService();

  bool _obscurePassword = true;
  bool _isSubmitting = false;

  String? _loginError;
  bool _needsVerification = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _loginError = null;
      _needsVerification = false;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _authService.login(
        identifier: _identifierController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      setState(() {
        _loginError = null;
      });

      widget.onLoginSuccess();
    } on MobileAuthException catch (error) {
      if (!mounted) return;

      setState(() {
        _needsVerification = error.statusCode == 403;
        _loginError =
            _needsVerification && !_identifierController.text.contains('@')
            ? 'Log in with your registered email and gUSo password to finish email verification.'
            : error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loginError = 'Unable to connect to gUSo. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AuthFormPage(
    title: 'Welcome back',
    subtitle: 'Log in to your gUSo account.',
    onBack: _isSubmitting ? () {} : widget.onBack,
    child: _buildLoginForm(context),
  );

  Widget _buildLoginForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AuthFieldLabel('Email or contact number'),
            TextFormField(
              controller: _identifierController,
              onChanged: (_) {
                if (_loginError != null) {
                  setState(() {
                    _loginError = null;
                  });
                }
              },
              autofillHints: const [
                AutofillHints.email,
                AutofillHints.telephoneNumber,
              ],
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              enabled: !_isSubmitting,
              style: TextStyle(color: context.authInk),
              decoration: const InputDecoration(
                errorMaxLines: 3,

                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email or contact number is required.';
                }

                return null;
              },
            ),

            const SizedBox(height: AppSpacing.md),

            const AuthFieldLabel('Password'),
            TextFormField(
              controller: _passwordController,
              onChanged: (_) {
                if (_loginError != null) {
                  setState(() {
                    _loginError = null;
                  });
                }
              },
              autofillHints: const [AutofillHints.password],
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              enabled: !_isSubmitting,
              onFieldSubmitted: (_) {
                _login();
              },
              style: TextStyle(color: context.authInk),
              decoration: InputDecoration(
                errorMaxLines: 3,

                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Password is required.';
                }

                return null;
              },
            ),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _isSubmitting ? null : widget.onForgotPassword,
                child: const Text('Forgot password?'),
              ),
            ),

            if (_loginError != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: context.authColors.error.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border: Border.all(color: context.authColors.error),
                ),
                child: Semantics(
                  liveRegion: true,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: context.authColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          _loginError!,
                          textAlign: TextAlign.start,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: context.authErrorText,
                                fontSize: 14,
                                height: 1.4,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_needsVerification &&
                  widget.onVerifyEmail != null &&
                  _identifierController.text.contains('@'))
                TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => widget.onVerifyEmail!(
                          _identifierController.text.trim().toLowerCase(),
                          _passwordController.text,
                        ),
                  child: const Text('Send verification code'),
                ),
              const SizedBox(height: AppSpacing.md),
            ],

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                ),
                onPressed: _isSubmitting ? null : _login,
                icon: _isSubmitting
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: BusyIndicator(
                          semanticsLabel: 'Logging in',
                          strokeWidth: 2,
                          color: context.authColors.primary,
                        ),
                      )
                    : const Icon(Icons.login_outlined),
                label: Text(_isSubmitting ? 'Logging in...' : 'Log in'),
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Don\'t have an account?',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.authMuted),
                ),
                TextButton(
                  onPressed: _isSubmitting ? null : widget.onRegister,
                  child: const Text('Create account'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
