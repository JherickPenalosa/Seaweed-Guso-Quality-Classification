import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/landing/landing_login_form.dart';
import '../../widgets/landing/landing_register_form.dart';
import '../../widgets/landing/auth_layout.dart';
import '../home/home_screen.dart';
import 'forgot_password_screen.dart';

enum AuthPage { login, register }

typedef AuthNavigationBuilder = Widget Function(VoidCallback action);

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.page,
    this.openRecovery = false,
    required this.navbar,
    required this.footer,
    this.service = const AuthService(),
  });
  final AuthPage page;
  final bool openRecovery;
  final AuthNavigationBuilder navbar, footer;
  final AuthService service;

  Route<void> route() => MaterialPageRoute<void>(
    settings: RouteSettings(name: '/${page.name}'),
    builder: (_) => this,
  );

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthService get _authService => widget.service;
  bool _authRequestInProgress = false;
  bool get _current => mounted && ModalRoute.isCurrentOf(context) == true;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.openRecovery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_current) _forgot();
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _switchTo(AuthPage page) {
    if (!_current) return;
    if (page == widget.page) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
      return;
    }
    Navigator.of(context).pushReplacement(
      AuthScreen(
        page: page,
        navbar: widget.navbar,
        footer: widget.footer,
        service: widget.service,
      ).route(),
    );
  }

  Future<void> _forgot() async {
    final action = await Navigator.of(context).push<ForgotPasswordReturnAction>(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/forgot-password'),
        builder: (ctx) {
          void back() =>
              Navigator.of(ctx).pop(ForgotPasswordReturnAction.login);
          return AuthLayout(
            navbar: widget.navbar(back),
            footer: widget.footer(
              () => Navigator.of(ctx).pop(ForgotPasswordReturnAction.register),
            ),
            onBack: back,
            recovery: true,
            child: const ForgotPasswordScreen(),
          );
        },
      ),
    );
    if (action == ForgotPasswordReturnAction.register) {
      _switchTo(AuthPage.register);
    }
  }

  @override
  Widget build(BuildContext context) {
    void login() => _switchTo(AuthPage.login);
    void register() => _switchTo(AuthPage.register);
    return AuthLayout(
      navbar: widget.navbar(login),
      footer: widget.footer(register),
      scroll: _scroll,
      onBack: () => Navigator.of(context).pop(),
      child: AbsorbPointer(
        absorbing: _authRequestInProgress,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.page == AuthPage.login)
              LandingLoginForm(
                key: const ValueKey('landing-login'),
                onLoginPressed: _handleLoginSubmission,
                onRegisterPressed: register,
                onForgotPasswordPressed: _forgot,
              )
            else
              LandingRegisterForm(
                key: const ValueKey('landing-register'),
                onRegisterPressed: _handleRegisterSubmission,
                onLoginPressed: login,
              ),
            if (_authRequestInProgress &&
                ModalRoute.isCurrentOf(context) == true)
              const LinearProgressIndicator(semanticsLabel: 'Please wait'),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLoginSubmission(
    String identifier,
    String password,
  ) async {
    if (_authRequestInProgress) return;

    if (identifier.trim().isEmpty || password.isEmpty) {
      _showMessage('Please enter your email or contact number and password.');
      return;
    }

    setState(() => _authRequestInProgress = true);
    try {
      // FastAPI authenticates this account and returns a JWT.
      // AuthService stores it for later session restoration.
      await _authService.login(
        identifier: identifier.trim(),
        password: password,
      );

      if (!mounted || !_current) return;
      FocusManager.instance.primaryFocus?.unfocus();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/classify'),
          builder: (_) => const HomeScreen(),
        ),
        (_) => false,
      );
    } catch (error) {
      if (!_current) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      // A registered but unverified user can resume OTP verification from
      // Login. This also helps when OTP sending failed at registration.
      if (message.toLowerCase().contains('not verified')) {
        // An existing unverified account can resume either verification
        // method. If login used a phone, the user may enter their registered
        // email in the dialog; if login used email, they may enter their phone.
        final verified = await _openAccountVerification(
          initialEmail: identifier.contains('@') ? identifier.trim() : '',
          initialPhone: identifier.contains('@') ? '' : identifier.trim(),
          password: password,
          allowEmail: true,
        );
        if (!_current) return;
        if (verified) {
          _switchTo(AuthPage.login);
          _showMessage('Account verified successfully. Please log in.');
        } else {
          _showMessage('Verify your email or phone before logging in.');
        }
      } else {
        _showMessage(message);
      }
    } finally {
      if (mounted) setState(() => _authRequestInProgress = false);
    }
  }

  Future<void> _handleRegisterSubmission(
    String firstName,
    String lastName,
    String email,
    String contactNumber,
    String password,
    String confirmPassword,
  ) async {
    if (_authRequestInProgress) return;

    if (firstName.trim().isEmpty) {
      _showMessage('Please enter your first name.');
      return;
    }
    if (lastName.trim().isEmpty) {
      _showMessage('Please enter your last name.');
      return;
    }
    if (contactNumber.trim().isEmpty) {
      _showMessage('Please enter your contact number.');
      return;
    }
    if (email.trim().isNotEmpty && !_looksLikeEmail(email.trim())) {
      _showMessage('Please enter a valid email address or leave it blank.');
      return;
    }
    if (password.length < 8) {
      _showMessage('Password must contain at least 8 characters.');
      return;
    }
    if (password != confirmPassword) {
      _showMessage('Passwords do not match.');
      return;
    }

    setState(() => _authRequestInProgress = true);
    try {
      await _authService.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        contactNumber: contactNumber,
        password: password,
        confirmPassword: confirmPassword,
      );

      if (!_current) return;
      // The account exists in PostgreSQL but still needs verification.
      // Email is optional. If supplied, the user may choose email or SMS;
      // otherwise only the existing SMS method is available.
      final verified = await _openAccountVerification(
        initialEmail: email.trim(),
        initialPhone: contactNumber.trim(),
        password: password,
        allowEmail: email.trim().isNotEmpty,
      );
      if (!_current) return;
      _switchTo(AuthPage.login);
      _showMessage(
        verified
            ? 'Registration and verification successful. Please log in.'
            : 'Account created but not verified. Log in to retry verification.',
      );
    } catch (error) {
      if (!_current) return;
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _authRequestInProgress = false);
    }
  }

  Future<bool> _openAccountVerification({
    required String initialEmail,
    required String initialPhone,
    required String password,
    required bool allowEmail,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AccountVerificationDialog(
        authService: _authService,
        initialEmail: initialEmail,
        initialPhone: initialPhone,
        accountPassword: password,
        allowEmail: allowEmail,
      ),
    );
    return result == true;
  }

  bool _looksLikeEmail(String email) {
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    return emailPattern.hasMatch(email);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

/// The backend verifies account ownership using the user's password and
/// validates a separate OTP purpose for each contact method.
enum _VerificationChannel { email, sms }

class _AccountVerificationDialog extends StatefulWidget {
  const _AccountVerificationDialog({
    required this.authService,
    required this.initialEmail,
    required this.initialPhone,
    required this.accountPassword,
    required this.allowEmail,
  });

  final AuthService authService;
  final String initialEmail;
  final String initialPhone;
  final String accountPassword;
  final bool allowEmail;

  @override
  State<_AccountVerificationDialog> createState() =>
      _AccountVerificationDialogState();
}

class _AccountVerificationDialogState
    extends State<_AccountVerificationDialog> {
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  final TextEditingController _codeController = TextEditingController();
  Timer? _resendTimer;
  int _resendSeconds = 0;
  bool _sendingCode = false;
  bool _verifyingCode = false;
  bool _codeRequested = false;
  String? _requestedDestination;
  String? _message;
  String? _error;
  late _VerificationChannel _channel;

  bool get _busy => _sendingCode || _verifyingCode;

  String get _destination => _channel == _VerificationChannel.email
      ? _emailController.text.trim().toLowerCase()
      : _phoneController.text.trim();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
    _phoneController = TextEditingController(text: widget.initialPhone);
    _channel = widget.allowEmail
        ? _VerificationChannel.email
        : _VerificationChannel.sms;
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _resetCodeRequest() {
    _resendTimer?.cancel();
    _codeController.clear();
    setState(() {
      _codeRequested = false;
      _requestedDestination = null;
      _resendSeconds = 0;
      _error = null;
      _message = null;
    });
  }

  void _selectChannel(_VerificationChannel channel) {
    if (_busy || channel == _channel) return;
    setState(() => _channel = channel);
    _resetCodeRequest();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  String _cleanError(Object error) =>
      error.toString().replaceFirst('Exception: ', '');

  Future<void> _sendCode() async {
    if (_busy || _resendSeconds > 0) return;
    final destination = _destination;
    if (_channel == _VerificationChannel.email) {
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(destination)) {
        setState(() => _error = 'Enter the email registered to this account.');
        return;
      }
    } else if (destination.isEmpty) {
      setState(() => _error = 'Enter the registered mobile number.');
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _sendingCode = true;
      _error = null;
      _message = null;
      _codeRequested = false;
      _requestedDestination = null;
      _codeController.clear();
    });

    try {
      if (_channel == _VerificationChannel.email) {
        await widget.authService.sendEmailOtp(
          email: destination,
          password: widget.accountPassword,
        );
      } else {
        await widget.authService.sendRegistrationOtp(
          contactNumber: destination,
          password: widget.accountPassword,
        );
      }
      if (!mounted) return;
      setState(() {
        _codeRequested = true;
        _requestedDestination = destination;
        _message = _channel == _VerificationChannel.email
            ? 'Email code requested. Check your inbox and Spam folder. '
                  'The code expires in 5 minutes.'
            : 'SMS OTP requested. Check your phone if real SMS delivery is '
                  'enabled, or your private FastAPI terminal in local test '
                  'mode. The code expires in 5 minutes.';
      });
      _startResendCooldown();
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _cleanError(error));
    } finally {
      if (mounted) setState(() => _sendingCode = false);
    }
  }

  Future<void> _verifyCode() async {
    if (_busy) return;
    final destination = _destination;
    final code = _codeController.text.trim();
    if (!_codeRequested || destination != _requestedDestination) {
      setState(() => _error = 'Request a new OTP for this contact method.');
      return;
    }
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _error = 'Enter exactly six digits from your OTP.');
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _verifyingCode = true;
      _error = null;
      _message = null;
    });

    try {
      final result = _channel == _VerificationChannel.email
          ? await widget.authService.verifyEmailOtp(
              email: destination,
              password: widget.accountPassword,
              code: code,
            )
          : await widget.authService.verifyRegistrationOtp(
              contactNumber: destination,
              password: widget.accountPassword,
              code: code,
            );
      if (!mounted) return;
      final verifiedKey = _channel == _VerificationChannel.email
          ? 'email_verified'
          : 'contact_verified';
      if (result['is_verified'] != true || result[verifiedKey] != true) {
        setState(() => _error = 'The server did not confirm verification.');
        return;
      }
      _codeController.clear();
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _cleanError(error));
    } finally {
      if (mounted) setState(() => _verifyingCode = false);
    }
  }

  Widget _channelChoice({
    required _VerificationChannel channel,
    required IconData icon,
    required String label,
  }) {
    final colors = Theme.of(context).colorScheme;
    final selected = _channel == channel;
    return OutlinedButton.icon(
      onPressed: _busy ? null : () => _selectChannel(channel),
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: selected ? colors.primary : colors.description,
        backgroundColor: selected ? colors.selection : colors.surface,
        side: BorderSide(color: selected ? colors.primary : colors.panelBorder),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isEmail = _channel == _VerificationChannel.email;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
        side: BorderSide(color: colors.primary),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 500,
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: colors.primary,
                    size: 28,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Verify your gUSo account',
                      style: TextStyle(
                        color: colors.heading,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Choose one verification method. We will send a six-digit '
                'code to the email address or phone number registered with '
                'your account.',
                style: TextStyle(color: colors.description, height: 1.4),
              ),
              const SizedBox(height: 18),
              if (widget.allowEmail)
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    _channelChoice(
                      channel: _VerificationChannel.email,
                      icon: Icons.email_outlined,
                      label: 'Verify via Email',
                    ),
                    _channelChoice(
                      channel: _VerificationChannel.sms,
                      icon: Icons.sms_outlined,
                      label: 'Verify via SMS',
                    ),
                  ],
                )
              else
                Text(
                  'No email was provided during registration. '
                  'Only mobile verification is available for this account.',
                  style: TextStyle(color: colors.description, height: 1.4),
                ),
              const SizedBox(height: 18),
              TextField(
                controller: isEmail ? _emailController : _phoneController,
                enabled: !_busy,
                keyboardType: isEmail
                    ? TextInputType.emailAddress
                    : TextInputType.phone,
                style: TextStyle(color: colors.heading),
                decoration: InputDecoration(
                  labelText: isEmail
                      ? 'Registered email address'
                      : 'Registered mobile number',
                  prefixIcon: Icon(
                    isEmail
                        ? Icons.alternate_email_rounded
                        : Icons.phone_android_outlined,
                  ),
                ),
                onChanged: (_) => _resetCodeRequest(),
              ),
              if (!isEmail) ...[
                const SizedBox(height: 8),
                Text(
                  'Real SMS requires an active provider and credits. '
                  'Development mode prints the OTP only in the private '
                  'FastAPI terminal for the designated test number.',
                  style: TextStyle(color: colors.muted, fontSize: 12),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _busy || _resendSeconds > 0 ? null : _sendCode,
                  icon: _sendingCode
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          isEmail ? Icons.send_outlined : Icons.sms_outlined,
                        ),
                  label: Text(
                    _sendingCode
                        ? 'Requesting code...'
                        : _resendSeconds > 0
                        ? 'Resend in ${_resendSeconds}s'
                        : _codeRequested
                        ? 'Resend OTP'
                        : 'Send OTP',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _codeController,
                enabled: !_busy && _codeRequested,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                maxLength: 6,
                style: TextStyle(color: colors.heading),
                decoration: const InputDecoration(
                  labelText: 'Six-digit verification code',
                  hintText: '000000',
                  prefixIcon: Icon(Icons.lock_outline_rounded),
                  counterText: '',
                ),
                onSubmitted: (_) => _verifyCode(),
              ),
              if (_message != null) ...[
                const SizedBox(height: 6),
                Text(
                  _message!,
                  style: TextStyle(color: colors.primary, height: 1.4),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(
                  _error!,
                  style: TextStyle(color: colors.error, height: 1.4),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 8,
                  children: [
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => Navigator.of(context).pop(false),
                      child: const Text('Verify later'),
                    ),
                    FilledButton.icon(
                      onPressed: _busy || !_codeRequested ? null : _verifyCode,
                      icon: _verifyingCode
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_circle_outline),
                      label: Text(
                        _verifyingCode ? 'Verifying...' : 'Verify OTP',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.isLight
                            ? colors.onPrimary
                            : Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
