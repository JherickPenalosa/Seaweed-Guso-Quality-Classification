import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import '../../app/theme.dart';
import 'auth_widgets.dart';
import '../../services/mobile_auth_service.dart';

enum ForgotPasswordReturnAction { login, register }

enum _RecoveryStep { request, reset, success }

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    this.onBackToLogin,
    this.onRegister,
    this.onRecoverySubmitted,
  });

  // Retained for compatibility with the existing Landing page.
  // The old simulated recovery callback is no longer invoked.
  final VoidCallback? onBackToLogin;
  final VoidCallback? onRegister;

  final void Function(String identifier)? onRecoverySubmitted;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final MobileAuthService _authService = const MobileAuthService();

  final _formKey = GlobalKey<FormState>();

  final _identifierController = TextEditingController();
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  _RecoveryStep _step = _RecoveryStep.request;

  bool _isSubmitting = false;
  bool _hideNewPassword = true;
  bool _hideConfirmPassword = true;

  String? _errorMessage;

  int _resendSeconds = 0;
  Timer? _resendTimer;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _identifierController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();

    setState(() {
      _resendSeconds = 60;
    });

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() {
          _resendSeconds = 0;
        });
      } else {
        setState(() {
          _resendSeconds--;
        });
      }
    });
  }

  void _returnToLogin() {
    if (_isSubmitting) return;

    final callback = widget.onBackToLogin;

    if (callback != null) {
      callback();
      return;
    }

    Navigator.of(context).pop(ForgotPasswordReturnAction.login);
  }

  void _returnToRegister() {
    if (_isSubmitting) return;

    if (widget.onRegister != null) {
      widget.onRegister!();
      return;
    }
    Navigator.of(context).pop(ForgotPasswordReturnAction.register);
  }

  Future<void> _requestRecovery({bool resend = false}) async {
    if (_isSubmitting) return;
    if (resend && _resendSeconds > 0) return;

    FocusScope.of(context).unfocus();

    if (!resend && !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final identifier = _identifierController.text.trim();

    if (identifier.isEmpty) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await _authService.requestPasswordReset(identifier: identifier);

      if (!mounted) return;

      setState(() {
        _step = _RecoveryStep.reset;
        if (resend) _codeController.clear();
      });

      _startResendCooldown();
    } on MobileAuthException catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage =
            'Unable to request a recovery code. '
            'Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _resetPassword() async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await _authService.confirmPasswordReset(
        identifier: _identifierController.text.trim(),
        code: _codeController.text.trim(),
        newPassword: _newPasswordController.text,
        confirmPassword: _confirmPasswordController.text,
      );

      if (!mounted) return;

      _codeController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();

      _resendTimer?.cancel();

      setState(() {
        _step = _RecoveryStep.success;
        _resendSeconds = 0;
        _errorMessage = null;
      });
    } on MobileAuthException catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage =
            'Unable to reset your password. '
            'Please try again.';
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
  Widget build(BuildContext context) {
    final request = _step == _RecoveryStep.request;
    final success = _step == _RecoveryStep.success;
    final channel = _identifierController.text.contains('@')
        ? 'email'
        : 'phone';
    final (title, subtitle, action) = switch (_step) {
      _RecoveryStep.request => (
        'Forgot password?',
        'Enter your verified email or contact number to receive a six-digit code.',
        'Send recovery code',
      ),
      _RecoveryStep.reset => (
        'Choose a new password',
        'If this $channel is verified, check your $channel for a six-digit code.',
        'Reset password',
      ),
      _RecoveryStep.success => (
        'Password reset',
        'Your password has been updated. Log in with your new password.',
        'Back to login',
      ),
    };
    return PopScope(
      canPop: widget.onBackToLogin == null && !_isSubmitting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.onBackToLogin != null) _returnToLogin();
      },
      child: AuthFormPage(
        title: title,
        subtitle: subtitle,
        onBack: _returnToLogin,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (success)
                const Icon(
                  Icons.check_circle_outline,
                  size: 56,
                  color: AppColors.primary,
                )
              else if (request)
                _buildRequestFields()
              else
                AutofillGroup(child: _buildResetFields()),
              if (_errorMessage != null)
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Color(0xFFFFB4AB),
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                ),
                onPressed: _isSubmitting
                    ? null
                    : switch (_step) {
                        _RecoveryStep.request => () => _requestRecovery(),
                        _RecoveryStep.reset => _resetPassword,
                        _RecoveryStep.success => _returnToLogin,
                      },
                child: _isSubmitting
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          semanticsLabel: 'Processing request',
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : Text(action, textAlign: TextAlign.center),
              ),
              if (_step == _RecoveryStep.reset)
                TextButton(
                  onPressed: _isSubmitting || _resendSeconds > 0
                      ? null
                      : () => _requestRecovery(resend: true),
                  style: TextButton.styleFrom(
                    disabledForegroundColor: AppColors.textSecondary,
                  ),
                  child: Text(
                    _resendSeconds > 0
                        ? 'Resend in ${_resendSeconds}s'
                        : 'Resend code',
                  ),
                ),
              if (!success)
                TextButton(
                  onPressed: _isSubmitting ? null : _returnToLogin,
                  child: const Text('Back to login'),
                ),
              if (request)
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account?",
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    TextButton(
                      onPressed: _isSubmitting ? null : _returnToRegister,
                      child: const Text('Create account'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthFieldLabel('Email or contact number'),

        TextFormField(
          controller: _identifierController,
          enabled: !_isSubmitting,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            errorMaxLines: 3,
            prefixIcon: Icon(Icons.person_search_outlined),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Email or contact number is required.';
            }
            return null;
          },
          onFieldSubmitted: (_) {
            _requestRecovery();
          },
        ),
      ],
    );
  }

  Widget _buildResetFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthFieldLabel('Recovery code'),

        TextFormField(
          controller: _codeController,
          enabled: !_isSubmitting,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          textAlign: TextAlign.center,
          autofillHints: const [AutofillHints.oneTimeCode],
          style: const TextStyle(
            color: AppColors.textPrimary,
            letterSpacing: 5,
            fontWeight: FontWeight.bold,
          ),
          decoration: const InputDecoration(errorMaxLines: 3, counterText: ''),
          validator: (value) {
            if (!RegExp(r'^\d{6}$').hasMatch(value?.trim() ?? '')) {
              return 'Enter a valid six-digit code.';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        const AuthFieldLabel('New password'),

        TextFormField(
          controller: _newPasswordController,
          enabled: !_isSubmitting,
          obscureText: _hideNewPassword,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            errorMaxLines: 3,
            helperText: '8 to 128 characters',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              tooltip: _hideNewPassword ? 'Show password' : 'Hide password',
              onPressed: () {
                setState(() {
                  _hideNewPassword = !_hideNewPassword;
                });
              },
              icon: Icon(
                _hideNewPassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.length < 8 || value.length > 128) {
              return 'Use 8–128 characters.';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        const AuthFieldLabel('Confirm new password'),

        TextFormField(
          controller: _confirmPasswordController,
          enabled: !_isSubmitting,
          obscureText: _hideConfirmPassword,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            errorMaxLines: 3,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              tooltip: _hideConfirmPassword
                  ? 'Show password confirmation'
                  : 'Hide password confirmation',
              onPressed: () {
                setState(() {
                  _hideConfirmPassword = !_hideConfirmPassword;
                });
              },
              icon: Icon(
                _hideConfirmPassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please confirm your password.';
            }

            if (value != _newPasswordController.text) {
              return 'Passwords do not match.';
            }

            return null;
          },
          onFieldSubmitted: (_) {
            _resetPassword();
          },
        ),
      ],
    );
  }
}
