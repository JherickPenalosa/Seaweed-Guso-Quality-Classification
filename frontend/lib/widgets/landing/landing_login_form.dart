import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'auth_layout.dart';

class LandingLoginForm extends StatefulWidget {
  const LandingLoginForm({
    super.key,
    this.busy = false,
    this.error,
    required this.onLoginPressed,
    required this.onRegisterPressed,
    required this.onForgotPasswordPressed,
  });

  final bool busy;
  final String? error;
  final void Function(String identifier, String password) onLoginPressed;

  final VoidCallback onRegisterPressed;
  final VoidCallback onForgotPasswordPressed;

  @override
  State<LandingLoginForm> createState() => _LandingLoginFormState();
}

class _LandingLoginFormState extends State<LandingLoginForm> {
  final TextEditingController _identifierController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back',
          style: TextStyle(
            color: colors.heading,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Log in to your gUSo account.',
          style: TextStyle(
            color: colors.description,
            fontSize: 14,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 30),

        TextField(
          controller: _identifierController,
          keyboardType: TextInputType.emailAddress,
          style: TextStyle(color: colors.heading),
          decoration: const InputDecoration(
            floatingLabelBehavior: FloatingLabelBehavior.always,
            labelText: 'Email or contact number',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
        ),

        const SizedBox(height: 18),

        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          style: TextStyle(color: colors.heading),
          onSubmitted: (_) {
            _submitLogin();
          },
          decoration: InputDecoration(
            floatingLabelBehavior: FloatingLabelBehavior.always,
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline_rounded),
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
        ),

        const SizedBox(height: 8),

        // =====================================================
        // FORGOT PASSWORD LINK
        // =====================================================
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: widget.onForgotPasswordPressed,
            style: TextButton.styleFrom(
              foregroundColor: colors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
            ),
            child: const Text(
              'Forgot password?',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ),

        const SizedBox(height: 12),

        AuthSubmitButton(
          busy: widget.busy,
          error: widget.error,
          busyLabel: 'Logging in...',
          label: 'Log in',
          icon: Icons.login_rounded,
          onPressed: _submitLogin,
        ),
        const SizedBox(height: 22),

        Center(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                "Don't have an account? ",
                style: TextStyle(color: colors.description, fontSize: 14),
              ),
              TextButton(
                onPressed: widget.onRegisterPressed,
                style: TextButton.styleFrom(
                  foregroundColor: colors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Register',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _submitLogin() {
    final identifier = _identifierController.text.trim();

    final password = _passwordController.text;

    widget.onLoginPressed(identifier, password);
  }
}
