import '../../widgets/common/busy_indicator.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../app/theme.dart';
import 'auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  final void Function(String email, String password) onRegistrationSuccess;
  final VoidCallback onBack;

  const RegisterScreen({
    super.key,
    required this.onRegistrationSuccess,
    required this.onBack,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const String _baseUrl = String.fromEnvironment(
    'GUSO_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _firstNameController = TextEditingController();

  final TextEditingController _lastNameController = TextEditingController();

  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _contactController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _getBackendError(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map) {
        final detail = decoded['detail'];

        if (detail is String && detail.isNotEmpty) {
          return detail;
        }

        if (detail is List && detail.isNotEmpty) {
          final first = detail.first;

          if (first is Map && first['msg'] is String) {
            return first['msg'] as String;
          }
        }
      }
    } catch (_) {
      // Use an appropriate HTTP error message instead.
    }

    switch (response.statusCode) {
      case 409:
        return 'The email or contact number is already registered.';

      case 422:
        return 'Please check your registration information.';

      case 429:
        return 'Too many requests. Please try again later.';

      case 500:
      case 502:
      case 503:
        return 'The gUSo server is temporarily unavailable.';

      default:
        return 'Registration failed '
            '(HTTP ${response.statusCode}).';
    }
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: context.authLight
                ? TextStyle(color: context.authColors.onError)
                : null,
          ),
          backgroundColor: context.authColors.error,
          duration: const Duration(seconds: 5),
        ),
      );
  }

  Future<void> _register() async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final firstName = _firstNameController.text.trim();

    final lastName = _lastNameController.text.trim();

    final email = _emailController.text.trim().toLowerCase();

    final contact = _contactController.text.trim();

    final password = _passwordController.text;

    final confirmPassword = _confirmPasswordController.text;

    setState(() {
      _isSubmitting = true;
    });

    bool registered = false;
    String? errorMessage;

    try {
      final uri = Uri.parse(
        '${_baseUrl.replaceFirst(RegExp(r"/$"), "")}/auth/register',
      );

      final response = await http
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'first_name': firstName,
              'last_name': lastName,
              'email': email,
              'contact_num': contact,
              'password': password,
              'confirm_password': confirmPassword,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 201) {
        errorMessage = _getBackendError(response);
      } else {
        final decoded = jsonDecode(response.body);

        if (decoded is! Map || decoded['user'] is! Map) {
          errorMessage =
              'The server returned an invalid registration response.';
        } else {
          final user = decoded['user'] as Map;

          if (user['email']?.toString().toLowerCase() != email) {
            errorMessage =
                'The server returned unexpected account information.';
          } else {
            registered = true;
          }
        }
      }
    } on TimeoutException {
      errorMessage =
          'Registration timed out. Check your connection '
          'before trying again.';
    } on http.ClientException {
      errorMessage =
          'Could not reach gUSo. Check your connection and try again.';
    } on FormatException {
      errorMessage = 'The server returned an invalid response.';
    } catch (_) {
      errorMessage =
          'Unable to complete registration. '
          'Please check your connection and try again.';
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }

    if (!mounted) return;

    if (!registered) {
      _showError(errorMessage ?? 'Registration failed.');
      return;
    }

    await _showSuccessDialog();

    if (!mounted) return;

    widget.onRegistrationSuccess(email, password);
  }

  Future<void> _showSuccessDialog() {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            scrollable: true,
            backgroundColor: context.authColors.surface,
            icon: Icon(
              Icons.mark_email_unread_outlined,
              color: context.authLight
                  ? context.authColors.primary
                  : AppColors.success,
              size: 46,
            ),
            title: Text(
              'Account created',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.authInk,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: Text(
              'Verify your email before logging in. We will send you a six-digit code.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.authMuted, height: 1.5),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Send code'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => AuthFormPage(
    title: 'Create your account',
    subtitle: 'We will send a verification code to your email.',
    onBack: _isSubmitting ? () {} : widget.onBack,
    child: _buildRegisterForm(context),
  );

  Widget _buildRegisterForm(BuildContext context) {
    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthFieldLabel('First name'),
            TextFormField(
              controller: _firstNameController,
              textInputAction: TextInputAction.next,
              enabled: !_isSubmitting,
              textCapitalization: TextCapitalization.words,
              style: TextStyle(color: context.authInk),
              decoration: const InputDecoration(
                errorMaxLines: 4,
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'First name is required.';
                }
                return null;
              },
              autofillHints: const [AutofillHints.givenName],
            ),

            const SizedBox(height: AppSpacing.md),

            const AuthFieldLabel('Last name'),
            TextFormField(
              controller: _lastNameController,
              textInputAction: TextInputAction.next,
              enabled: !_isSubmitting,
              textCapitalization: TextCapitalization.words,
              style: TextStyle(color: context.authInk),
              decoration: const InputDecoration(
                errorMaxLines: 4,
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Last name is required.';
                }
                return null;
              },
              autofillHints: const [AutofillHints.familyName],
            ),

            const SizedBox(height: AppSpacing.md),

            const AuthFieldLabel('Email'),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              enabled: !_isSubmitting,
              autocorrect: false,
              enableSuggestions: false,
              style: TextStyle(color: context.authInk),
              decoration: const InputDecoration(
                errorMaxLines: 4,
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (value) {
                final email = value?.trim() ?? '';

                if (email.isEmpty) {
                  return 'Email is required for OTP verification.';
                }

                final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

                if (!emailPattern.hasMatch(email)) {
                  return 'Enter a valid email address.';
                }

                return null;
              },
              autofillHints: const [AutofillHints.email],
            ),

            const SizedBox(height: AppSpacing.md),

            const AuthFieldLabel('Contact number'),
            TextFormField(
              controller: _contactController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              enabled: !_isSubmitting,
              style: TextStyle(color: context.authInk),
              decoration: const InputDecoration(
                errorMaxLines: 4,
                helperText: '10 or 11 digits',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (value) {
                final contact = value?.trim() ?? '';

                if (contact.isEmpty) {
                  return 'Contact number is required.';
                }

                final digitsOnly = RegExp(r'^[0-9]+$');

                if (!digitsOnly.hasMatch(contact)) {
                  return 'Contact number must contain numbers only.';
                }

                if (contact.length < 10 || contact.length > 11) {
                  return 'Enter a valid 10 or 11-digit contact number.';
                }

                return null;
              },
              autofillHints: const [AutofillHints.telephoneNumber],
            ),

            const SizedBox(height: AppSpacing.md),

            const AuthFieldLabel('Create password'),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              enabled: !_isSubmitting,
              style: TextStyle(color: context.authInk),
              decoration: InputDecoration(
                errorMaxLines: 4,
                helperText: '8 to 128 characters',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                  onPressed: _isSubmitting
                      ? null
                      : () {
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

                if (value.length < 8) {
                  return 'Password must be at least 8 characters.';
                }

                if (value.length > 128) {
                  return 'Password must be at most 128 characters.';
                }

                return null;
              },
              autofillHints: const [AutofillHints.newPassword],
            ),

            const SizedBox(height: AppSpacing.md),

            const AuthFieldLabel('Confirm password'),
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              textInputAction: TextInputAction.done,
              enabled: !_isSubmitting,
              onFieldSubmitted: (_) {
                _register();
              },
              style: TextStyle(color: context.authInk),
              decoration: InputDecoration(
                errorMaxLines: 4,
                prefixIcon: const Icon(Icons.lock_reset_outlined),
                suffixIcon: IconButton(
                  tooltip: _obscureConfirmPassword
                      ? 'Show password confirmation'
                      : 'Hide password confirmation',
                  onPressed: _isSubmitting
                      ? null
                      : () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please confirm your password.';
                }

                if (value != _passwordController.text) {
                  return 'Passwords do not match.';
                }

                return null;
              },
              autofillHints: const [AutofillHints.newPassword],
            ),

            const SizedBox(height: AppSpacing.xl),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                ),
                onPressed: _isSubmitting ? null : _register,
                icon: _isSubmitting
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: BusyIndicator(
                          semanticsLabel: 'Creating account',
                          strokeWidth: 2,
                          color: context.authColors.primary,
                        ),
                      )
                    : const Icon(Icons.person_add_alt_1_outlined),
                label: Text(
                  _isSubmitting ? 'Creating account...' : 'Create account',
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Already have an account?',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.authMuted),
                ),
                TextButton(
                  onPressed: _isSubmitting ? null : widget.onBack,
                  child: const Text('Log in'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
