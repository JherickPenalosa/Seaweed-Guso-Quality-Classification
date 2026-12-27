import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../widgets/common/loading_state.dart';
import '../../widgets/common/status_banner.dart';
import '../../services/auth_service.dart';

enum ForgotPasswordReturnAction { login, register }

enum _RecoveryStage { requestCode, resetPassword }

enum _Operation { request, resend, reset }

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.service = const AuthService()});
  final AuthService service;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  AuthService get _authService => widget.service;
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  _RecoveryStage _stage = _RecoveryStage.requestCode;
  String _requestedIdentifier = '';
  String? _feedback;
  _Operation? _operation;
  bool get _busy => _operation != null;
  bool _feedbackError = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;
  int _resendSeconds = 0;
  Timer? _resendTimer;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _identifierController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _backToLanding(ForgotPasswordReturnAction action) {
    if (_busy) return;
    Navigator.of(context).pop(action);
  }

  void _showFeedback(String message) {
    if (!mounted) return;
    setState(() {
      _feedbackError = true;
      _feedback = message;
    });
  }

  String _messageFrom(Object error) {
    final text = error.toString();
    return text.startsWith('Exception: ')
        ? text.substring('Exception: '.length)
        : text;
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

  Future<void> _requestCode({bool resend = false}) async {
    if (_busy || (resend && _resendSeconds > 0)) return;

    final identifier = resend
        ? _requestedIdentifier
        : _identifierController.text.trim();

    if (identifier.length < 5) {
      _showFeedback('Enter your registered email or contact number.');
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _operation = resend ? _Operation.resend : _Operation.request;
      _feedback = null;
    });

    try {
      await _authService.requestPasswordReset(identifier: identifier);
      if (!mounted || ModalRoute.isCurrentOf(context) != true) return;
      setState(() {
        _requestedIdentifier = identifier;
        _stage = _RecoveryStage.resetPassword;
        _codeController.clear();
        _feedbackError = false;
        _feedback =
            'If this account has a verified recovery number, '
            'a six-digit code will be sent to it. Enter the code below.';
      });
      _startResendCooldown();
    } catch (error) {
      _showFeedback(_messageFrom(error));
    } finally {
      if (mounted) setState(() => _operation = null);
    }
  }

  Future<void> _confirmReset() async {
    if (_busy) return;

    final code = _codeController.text.trim();
    final newPassword = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      _showFeedback('Enter exactly six digits from your recovery code.');
      return;
    }
    if (newPassword.length < 8 || newPassword.length > 128) {
      _showFeedback('The new password must be 8–128 characters long.');
      return;
    }
    if (newPassword != confirmPassword) {
      _showFeedback('The passwords do not match.');
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _operation = _Operation.reset;
      _feedback = null;
    });

    try {
      await _authService.confirmPasswordReset(
        identifier: _requestedIdentifier,
        code: code,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      if (!mounted || ModalRoute.isCurrentOf(context) != true) return;

      // Do not retain the OTP or new password after a successful reset.
      _codeController.clear();
      _passwordController.clear();
      _confirmPasswordController.clear();

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          final colors = Theme.of(dialogContext).colorScheme;
          return AlertDialog(
            backgroundColor: colors.surface,
            title: Text(
              'Password updated',
              style: TextStyle(color: colors.heading),
            ),
            content: Text(
              'Your password was reset successfully. '
              'Please log in with your new password.',
              style: TextStyle(color: colors.description),
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.isLight
                      ? colors.onPrimary
                      : Colors.black,
                ),
                child: const Text('RETURN TO LOGIN'),
              ),
            ],
          );
        },
      );
      if (!mounted || ModalRoute.isCurrentOf(context) != true) return;
      Navigator.of(context).pop(ForgotPasswordReturnAction.login);
    } catch (error) {
      _showFeedback(_messageFrom(error));
    } finally {
      if (mounted) setState(() => _operation = null);
    }
  }

  void _editIdentifier() {
    if (_busy) return;
    _resendTimer?.cancel();
    _codeController.clear();
    _passwordController.clear();
    _confirmPasswordController.clear();
    setState(() {
      _stage = _RecoveryStage.requestCode;
      _requestedIdentifier = '';
      _resendSeconds = 0;
      _feedback = null;
    });
  }

  InputDecoration _inputDecoration(String hint, IconData icon) =>
      InputDecoration(
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelText: hint,
        prefixIcon: Icon(icon),
      );

  Widget _primaryAction({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _busy ? null : onPressed,
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.disabled)) {
              return colors.selection;
            }
            if (states.contains(WidgetState.hovered)) {
              return colors.isLight ? const Color(0xFF205D16) : Colors.white;
            }
            return colors.primary;
          }),
          foregroundColor: WidgetStatePropertyAll(
            _busy ? colors.heading : colors.buttonInk,
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
          ),
        ),
        icon: _busy && _operation != _Operation.resend
            ? const BusyIcon()
            : Icon(icon),
        label: Text(switch (_operation) {
          _Operation.request => 'Sending code...',
          _Operation.reset => 'Resetting password...',
          _ => label,
        }),
      ),
    );
  }

  Widget _requestForm() {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Enter the email or contact number associated with your gUSo '
          'account. A recovery code can only be sent to its previously '
          'verified mobile number.',
          style: TextStyle(
            color: colors.description,
            fontSize: 15,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 28),
        TextField(
          controller: _identifierController,
          enabled: !_busy,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          style: TextStyle(color: colors.heading),
          onSubmitted: (_) => _requestCode(),
          decoration: _inputDecoration(
            'Email or contact number',
            Icons.person_search_outlined,
          ),
        ),
        const SizedBox(height: 24),
        _primaryAction(
          label: 'Send recovery code',
          icon: Icons.send_outlined,
          onPressed: () => _requestCode(),
        ),
      ],
    );
  }

  Widget _resetForm() {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Check the phone number verified on your account. '
          'The code expires after 5 minutes.',
          style: TextStyle(
            color: colors.description,
            fontSize: 15,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Recovery requested for: $_requestedIdentifier',
          style: TextStyle(color: colors.heading),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: _busy ? null : _editIdentifier,
            child: const Text('Use another email or phone number'),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _codeController,
          enabled: !_busy,
          autofocus: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          maxLength: 6,
          style: TextStyle(color: colors.heading),
          decoration: _inputDecoration(
            'Six-digit recovery code',
            Icons.pin_outlined,
          ).copyWith(counterText: ''),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _passwordController,
          enabled: !_busy,
          obscureText: !_showNewPassword,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          style: TextStyle(color: colors.heading),
          decoration:
              _inputDecoration(
                'New password (8 characters minimum)',
                Icons.lock_outline_rounded,
              ).copyWith(
                suffixIcon: IconButton(
                  tooltip: _showNewPassword ? 'Hide password' : 'Show password',
                  onPressed: () => setState(() {
                    _showNewPassword = !_showNewPassword;
                  }),
                  icon: Icon(
                    _showNewPassword ? Icons.visibility_off : Icons.visibility,
                  ),
                ),
              ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _confirmPasswordController,
          enabled: !_busy,
          obscureText: !_showConfirmPassword,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          style: TextStyle(color: colors.heading),
          onSubmitted: (_) => _confirmReset(),
          decoration:
              _inputDecoration(
                'Confirm new password',
                Icons.lock_reset_rounded,
              ).copyWith(
                suffixIcon: IconButton(
                  tooltip: _showConfirmPassword
                      ? 'Hide confirmation password'
                      : 'Show confirmation password',
                  onPressed: () => setState(() {
                    _showConfirmPassword = !_showConfirmPassword;
                  }),
                  icon: Icon(
                    _showConfirmPassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                ),
              ),
        ),
        const SizedBox(height: 24),
        _primaryAction(
          label: 'Reset password',
          icon: Icons.lock_reset_rounded,
          onPressed: () => _confirmReset(),
        ),
        const SizedBox(height: 14),
        Center(
          child: TextButton.icon(
            onPressed: _busy || _resendSeconds > 0
                ? null
                : () => _requestCode(resend: true),
            icon: _operation == _Operation.resend
                ? const BusyIcon()
                : const Icon(Icons.refresh_rounded),
            label: Text(
              _operation == _Operation.resend
                  ? 'Resending code...'
                  : _resendSeconds > 0
                  ? 'Resend code in ${_resendSeconds}s'
                  : 'Resend recovery code',
            ),
          ),
        ),
      ],
    );
  }

  Widget _navigationLinks() {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        const SizedBox(height: 26),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Remember your password? ',
              style: TextStyle(color: colors.description, fontSize: 14),
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => _backToLanding(ForgotPasswordReturnAction.login),
              child: const Text('Log in'),
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              "Don't have an account? ",
              style: TextStyle(color: colors.description, fontSize: 14),
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => _backToLanding(ForgotPasswordReturnAction.register),
              child: const Text('Register'),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _stage == _RecoveryStage.requestCode
              ? 'Forgot password?'
              : 'Reset your password',
          style: TextStyle(
            color: colors.heading,
            fontSize: 30,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        if (_feedback != null) ...[
          StatusBanner(
            kind: _feedbackError ? StatusKind.error : StatusKind.info,
            message: _feedback!,
          ),
          const SizedBox(height: 18),
        ],
        if (_stage == _RecoveryStage.requestCode)
          _requestForm()
        else
          _resetForm(),
        _navigationLinks(),
      ],
    );
  }
}
