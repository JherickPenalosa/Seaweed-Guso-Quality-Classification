import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'auth_layout.dart';

class LandingRegisterForm extends StatefulWidget {
  const LandingRegisterForm({
    super.key,
    this.busy = false,
    this.error,
    required this.onRegisterPressed,
    required this.onLoginPressed,
  });

  final bool busy;
  final String? error;
  final void Function(
    String firstName,
    String lastName,
    String email,
    String contactNumber,
    String password,
    String confirmPassword,
  )
  onRegisterPressed;

  final VoidCallback onLoginPressed;

  @override
  State<LandingRegisterForm> createState() => _LandingRegisterFormState();
}

class _LandingRegisterFormState extends State<LandingRegisterForm> {
  final TextEditingController _firstNameController = TextEditingController();

  final TextEditingController _lastNameController = TextEditingController();

  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _contactNumberController =
      TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _contactNumberController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create your gUSo account',
              style: TextStyle(
                color: colors.heading,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Use your contact number to sign up. Email is optional.',
              style: TextStyle(
                color: colors.description,
                fontSize: 14,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            _buildNameFields(constraints.maxWidth),

            const SizedBox(height: 16),

            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: TextStyle(color: colors.heading),
              decoration: const InputDecoration(
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelText: 'Email (optional)',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _contactNumberController,
              keyboardType: TextInputType.phone,
              style: TextStyle(color: colors.heading),
              decoration: const InputDecoration(
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelText: 'Contact number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: TextStyle(color: colors.heading),
              decoration: InputDecoration(
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelText: 'Create password',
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

            const SizedBox(height: 16),

            TextField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              style: TextStyle(color: colors.heading),
              onSubmitted: (_) {
                _submitRegistration();
              },
              decoration: InputDecoration(
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelText: 'Confirm password',
                prefixIcon: const Icon(Icons.verified_user_outlined),
                suffixIcon: IconButton(
                  tooltip: _obscureConfirmPassword
                      ? 'Show password'
                      : 'Hide password',
                  onPressed: () {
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
            ),

            const SizedBox(height: 24),

            AuthSubmitButton(
              busy: widget.busy,
              error: widget.error,
              busyLabel: 'Creating account...',
              label: 'Create account',
              icon: Icons.person_add_alt_1_rounded,
              onPressed: _submitRegistration,
            ),
            const SizedBox(height: 18),

            Center(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: TextStyle(color: colors.description, fontSize: 14),
                  ),
                  TextButton(
                    onPressed: widget.onLoginPressed,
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
                      'Log in',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
          ],
        );
      },
    );
  }

  Widget _buildNameFields(double availableWidth) {
    final colors = Theme.of(context).colorScheme;
    final stackNames = availableWidth < 440;

    final firstNameField = TextField(
      controller: _firstNameController,
      textCapitalization: TextCapitalization.words,
      style: TextStyle(color: colors.heading),
      decoration: const InputDecoration(
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelText: 'First name',
        prefixIcon: Icon(Icons.person_outline_rounded),
      ),
    );

    final lastNameField = TextField(
      controller: _lastNameController,
      textCapitalization: TextCapitalization.words,
      style: TextStyle(color: colors.heading),
      decoration: const InputDecoration(
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelText: 'Last name',
        prefixIcon: Icon(Icons.person_outline_rounded),
      ),
    );

    if (stackNames) {
      return Column(
        children: [firstNameField, const SizedBox(height: 16), lastNameField],
      );
    }

    return Row(
      children: [
        Expanded(child: firstNameField),
        const SizedBox(width: 14),
        Expanded(child: lastNameField),
      ],
    );
  }

  void _submitRegistration() {
    final firstName = _firstNameController.text.trim();

    final lastName = _lastNameController.text.trim();

    final email = _emailController.text.trim();

    final contactNumber = _contactNumberController.text.trim();

    final password = _passwordController.text;

    final confirmPassword = _confirmPasswordController.text;

    widget.onRegisterPressed(
      firstName,
      lastName,
      email,
      contactNumber,
      password,
      confirmPassword,
    );
  }
}
