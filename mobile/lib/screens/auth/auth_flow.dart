import '../../widgets/common/busy_indicator.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/layout/main_layout.dart';

import '../../app/theme.dart';
import 'auth_widgets.dart';
import 'forgot_password_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'welcome_screen.dart';

enum AuthPage { welcome, login, register, forgotPassword, verifyEmail }

class AuthFlow extends StatefulWidget {
  const AuthFlow({super.key});

  @override
  State<AuthFlow> createState() => _AuthFlowState();
}

class _AuthFlowState extends State<AuthFlow> {
  ({String email, String password})? _pending;
  AuthPage _currentPage = AuthPage.welcome;

  void _goToWelcome() {
    setState(() {
      _currentPage = AuthPage.welcome;
    });
  }

  void _goToLogin() {
    setState(() {
      _pending = null;
      _currentPage = AuthPage.login;
    });
  }

  void _goToRegister() {
    setState(() {
      _currentPage = AuthPage.register;
    });
  }

  void _goToForgotPassword() {
    setState(() {
      _currentPage = AuthPage.forgotPassword;
    });
  }

  void _goToVerifyEmail(String email, String password) {
    setState(() {
      _pending = (email: email, password: password);
      _currentPage = AuthPage.verifyEmail;
    });
  }

  void _loginSuccess() {
    context.read<AuthProvider>().syncWithBackendSession();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    if (authProvider.isAuthenticated) {
      return const MainLayout();
    }

    final light = context.select<SettingsProvider, bool>((s) => s.lightMode);
    return Theme(
      data: light ? authLightTheme : Theme.of(context),
      child: _signedOutPage(),
    );
  }

  Widget _signedOutPage() {
    switch (_currentPage) {
      case AuthPage.welcome:
        return WelcomeScreen(onLogin: _goToLogin, onRegister: _goToRegister);

      case AuthPage.login:
        return LoginScreen(
          onLoginSuccess: _loginSuccess,
          onVerifyEmail: _goToVerifyEmail,
          onRegister: _goToRegister,
          onForgotPassword: _goToForgotPassword,
          onBack: _goToWelcome,
        );

      case AuthPage.register:
        return RegisterScreen(
          onRegistrationSuccess: _goToVerifyEmail,
          onBack: _goToLogin,
        );

      case AuthPage.forgotPassword:
        return ForgotPasswordScreen(
          onBackToLogin: _goToLogin,
          onRegister: _goToRegister,
        );

      case AuthPage.verifyEmail:
        return _RegistrationEmailOtpScreen(
          email: _pending!.email,
          password: _pending!.password,
          onVerified: () {
            _goToLogin();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Email verified. You can now log in.'),
              ),
            );
          },
          onBackToLogin: _goToLogin,
        );
    }
  }
}

class _OtpRequestException implements Exception {
  const _OtpRequestException(this.message);

  final String message;
}

class _RegistrationEmailOtpScreen extends StatefulWidget {
  const _RegistrationEmailOtpScreen({
    required this.email,
    required this.password,
    required this.onVerified,
    required this.onBackToLogin,
  });

  final String email;
  final String password;
  final VoidCallback onVerified;
  final VoidCallback onBackToLogin;

  @override
  State<_RegistrationEmailOtpScreen> createState() =>
      _RegistrationEmailOtpScreenState();
}

class _RegistrationEmailOtpScreenState
    extends State<_RegistrationEmailOtpScreen> {
  static const String _baseUrl = String.fromEnvironment(
    'GUSO_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sendCode();
    });
  }

  final _codeController = TextEditingController();

  Timer? _cooldownTimer;

  bool _isSubmitting = false;
  bool _codeRequested = false;

  int _cooldown = 0;
  String? _message;
  bool _isError = false;

  @override
  void dispose() {
    _cooldownTimer?.cancel();

    _codeController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, dynamic> payload,
  ) async {
    final response = await http
        .post(
          Uri.parse('$_baseUrl$endpoint'),
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 30));

    Map<String, dynamic> data = {};

    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map) {
        data = Map<String, dynamic>.from(decoded);
      }
    } on FormatException {
      // Report the HTTP status for non-JSON errors.
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = data['detail'];

      throw _OtpRequestException(
        detail is String
            ? detail
            : 'Request failed (HTTP ${response.statusCode}).',
      );
    }

    return data;
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();

    setState(() {
      _cooldown = 60;
    });

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_cooldown <= 1) {
        timer.cancel();

        setState(() {
          _cooldown = 0;
        });
      } else {
        setState(() {
          _cooldown--;
        });
      }
    });
  }

  void _showFeedback(String message, {required bool error}) {
    if (!mounted) return;

    setState(() {
      _message = message;
      _isError = error;
    });
  }

  Future<void> _sendCode() async {
    if (_isSubmitting || _cooldown > 0) return;

    FocusScope.of(context).unfocus();

    final email = widget.email;

    final password = widget.password;

    if (!_isValidEmail(email)) {
      _showFeedback('Enter your registered email address.', error: true);
      return;
    }

    if (password.isEmpty) {
      _showFeedback('Enter your registered account password.', error: true);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _message = null;
    });

    try {
      await _post('/auth/otp/email/send', {
        'email': email,
        'password': password,
      });

      if (!mounted) return;

      setState(() {
        _codeController.clear();
        _codeRequested = true;
      });

      _startCooldown();

      _showFeedback('Check your inbox and spam folder.', error: false);
    } on _OtpRequestException catch (error) {
      _showFeedback(error.message, error: true);
    } on TimeoutException {
      _showFeedback('The request timed out. Please try again.', error: true);
    } catch (_) {
      _showFeedback(
        'Could not reach gUSo. Check your connection and try again.',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _verifyCode() async {
    if (_isSubmitting || !_codeRequested) return;

    FocusScope.of(context).unfocus();

    final code = _codeController.text.trim();

    if (!RegExp(r'^[0-9]{6}$').hasMatch(code)) {
      _showFeedback('Enter the six-digit verification code.', error: true);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _message = null;
    });

    try {
      final response = await _post('/auth/otp/email/verify', {
        'email': widget.email,
        'password': widget.password,
        'code': code,
      });

      if (!mounted) return;

      if (response['email_verified'] != true ||
          response['is_verified'] != true) {
        _showFeedback('Email verification is not yet complete.', error: true);
        return;
      }

      _cooldownTimer?.cancel();

      widget.onVerified();
    } on _OtpRequestException catch (error) {
      _showFeedback(error.message, error: true);
    } on TimeoutException {
      _showFeedback('Verification timed out. Please try again.', error: true);
    } catch (_) {
      _showFeedback(
        'Unable to verify the code. Check your connection.',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final parts = widget.email.split('@');
    final destination = '${parts.first.substring(0, 1)}***@${parts.last}';
    final busy = _isSubmitting;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !busy) widget.onBackToLogin();
      },
      child: AuthFormPage(
        title: 'Verify your email',
        subtitle: _codeRequested
            ? 'Enter the six-digit code sent to $destination.'
            : 'Verification email for $destination',
        onBack: busy ? () {} : widget.onBackToLogin,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.mark_email_unread_outlined,
              color: context.authColors.primary,
              size: 42,
            ),
            const SizedBox(height: 20),
            if (_codeRequested) ...[
              const AuthFieldLabel('Verification code'),
              TextField(
                controller: _codeController,
                autofocus: true,
                enabled: !busy,
                autofillHints: const [AutofillHints.oneTimeCode],
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 6,
                ),
                decoration: const InputDecoration(hintText: '------'),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                onSubmitted: (_) => _verifyCode(),
                onChanged: (_) {
                  if (_isError) setState(() => _message = null);
                },
              ),
              const SizedBox(height: 12),
            ],
            if (_message != null)
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    _message!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _isError
                          ? context.authErrorText
                          : context.authMuted,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
              ),
              onPressed: busy
                  ? null
                  : (_codeRequested ? _verifyCode : _sendCode),
              child: busy
                  ? SizedBox.square(
                      dimension: 20,
                      child: BusyIndicator(
                        semanticsLabel: 'Processing request',
                        strokeWidth: 2,
                        color: context.authColors.primary,
                      ),
                    )
                  : Text(_codeRequested ? 'Verify account' : 'Send code'),
            ),
            if (_codeRequested)
              TextButton(
                onPressed: busy || _cooldown > 0 ? null : _sendCode,
                style: TextButton.styleFrom(
                  disabledForegroundColor: context.authMuted,
                ),
                child: Text(
                  _cooldown > 0 ? 'Resend in ${_cooldown}s' : 'Resend code',
                ),
              ),
            TextButton(
              onPressed: busy ? null : widget.onBackToLogin,
              child: const Text('Back to login'),
            ),
          ],
        ),
      ),
    );
  }
}
