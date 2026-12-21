import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../widgets/layout/page_content.dart';
import '../../widgets/common/confirmation_dialog.dart';
import '../../providers/classification_provider.dart';
import '../../providers/settings_provider.dart';
import '../../screens/landing/landing_screen.dart';
import '../../services/auth_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return SingleChildScrollView(
      child: PageContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.settings_outlined,
                  size: 32,
                  color: AppColors.primary,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose what appears in your results and manage your account.',
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            _SettingsSection(
              title: 'Result display',
              icon: Icons.visibility_outlined,
              children: [
                SwitchListTile(
                  value: settings.showConfidence,
                  onChanged: settings.setShowConfidence,
                  activeThumbColor: AppColors.primary,
                  title: const Text('Show confidence'),
                  subtitle: const Text(
                    'Show how confident the model is in the quality grade.',
                  ),
                ),
                const Divider(
                  color: Colors.white12,
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                ),
                SwitchListTile(
                  value: settings.showImageQuality,
                  onChanged: settings.setShowImageQuality,
                  activeThumbColor: AppColors.primary,
                  title: const Text('Show image quality'),
                  subtitle: const Text(
                    'Include the photo quality assessment in your results.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _SettingsSection(
              title: 'Classification',
              icon: Icons.tune_rounded,
              children: [
                SwitchListTile(
                  value: settings.confirmBeforeDiscard,
                  onChanged: settings.setConfirmBeforeDiscard,
                  activeThumbColor: AppColors.primary,
                  title: const Text('Confirm before discarding results'),
                  subtitle: const Text(
                    'Ask before discarding an unsaved result to upload another photo.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _buildAboutSection(),
            const SizedBox(height: 24),
            Material(
              color: const Color(0xFF281718),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.large),
                side: const BorderSide(color: Color(0x88EF5757)),
              ),
              clipBehavior: Clip.antiAlias,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: _DeleteAccountTile(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection() {
    return _SettingsSection(
      title: 'About',
      icon: Icons.info_outline,
      children: [
        const ListTile(
          leading: Icon(Icons.eco_outlined, color: AppColors.primary),
          title: Text(
            'gUSo',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            'Seaweed-Guso Quality Classification Using Image Processing',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        const Divider(
          color: Colors.white12,
          height: 1,
          indent: 20,
          endIndent: 20,
        ),
        ListTile(
          leading: const Icon(Icons.info_outline, color: AppColors.primary),
          title: const Text(
            'Platform',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: const Text(
            'Flutter Web',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Active',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Permanently deletes the authenticated account only after the server
/// validates the session, password, and explicit DELETE confirmation.
/// No account or saved history is removed locally unless FastAPI confirms.
class _DeleteAccountTile extends StatefulWidget {
  const _DeleteAccountTile();

  @override
  State<_DeleteAccountTile> createState() => _DeleteAccountTileState();
}

class _DeleteAccountTileState extends State<_DeleteAccountTile> {
  static const String _apiBaseUrl = String.fromEnvironment(
    'GUSO_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  bool _isDeleting = false;

  Future<void> _onDeletePressed() async {
    if (_isDeleting) return;

    final password = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DeleteAccountConfirmationDialog(),
    );

    if (!mounted || password == null) return;
    setState(() => _isDeleting = true);

    bool serverConfirmedDeletion = false;
    try {
      final response = await http
          .delete(
            Uri.parse('$_apiBaseUrl/auth/me'),
            headers: {
              ...AuthService.authorizationHeaders,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'password': password, 'confirmation': 'DELETE'}),
          )
          .timeout(const Duration(seconds: 30));

      dynamic responseData;
      try {
        responseData = jsonDecode(response.body);
      } on FormatException {
        throw Exception(
          'Unexpected server response (HTTP ${response.statusCode}).',
        );
      }

      if (response.statusCode != 200) {
        var message = 'Account deletion failed (HTTP ${response.statusCode}).';
        if (responseData is Map && responseData['detail'] is String) {
          message = responseData['detail'] as String;
        }
        throw Exception(message);
      }

      if (responseData is! Map || responseData['deleted'] != true) {
        throw Exception('The server did not confirm account deletion.');
      }

      serverConfirmedDeletion = true;

      // The backend transaction has completed. Now clear all local state.
      await AuthService.clearSession();
      if (!mounted) return;
      context.read<ClassificationProvider>().clearHistory();

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LandingScreen()),
        (route) => false,
      );
    } on TimeoutException {
      _notify(
        'The request timed out. Check whether the account still exists '
        'before trying to delete it again.',
      );
    } on http.ClientException {
      _notify('Cannot reach the gUSo backend. Check your connection.');
    } catch (error) {
      if (serverConfirmedDeletion) {
        _notify(
          'Your account was deleted on the server, but browser sign-out '
          "did not finish. Clear this site's stored data before reuse.",
        );
      } else {
        _notify(error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      enabled: !_isDeleting,
      leading: _isDeleting
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.delete_forever_outlined, color: AppColors.error),
      title: Text(
        _isDeleting ? 'Deleting account...' : 'Delete account',
        style: const TextStyle(
          color: AppColors.error,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: const Text(
        'Permanently remove your account, saved classifications, and images.',
        style: TextStyle(color: AppColors.textSecondary),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textSecondary,
      ),
      onTap: _isDeleting ? null : _onDeletePressed,
    );
  }
}

/// A separate stateful dialog owns and disposes its text controllers.
/// Only the password is passed to the caller, and only after the user
/// types DELETE exactly. No credentials are written to browser storage.
class _DeleteAccountConfirmationDialog extends StatefulWidget {
  const _DeleteAccountConfirmationDialog();

  @override
  State<_DeleteAccountConfirmationDialog> createState() =>
      _DeleteAccountConfirmationDialogState();
}

class _DeleteAccountConfirmationDialogState
    extends State<_DeleteAccountConfirmationDialog> {
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  bool get _canConfirm =>
      _passwordController.text.isNotEmpty &&
      _confirmationController.text == 'DELETE';

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConfirmationDialog(
      title: 'Delete your gUSo account?',
      icon: Icons.warning_amber_rounded,
      destructive: true,
      action: 'Delete permanently',
      onConfirm: _canConfirm
          ? () => Navigator.of(context).pop(_passwordController.text)
          : null,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This action cannot be undone. Your account, all saved '
            'classification results, and stored photos will be '
            'permanently removed from the active database.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 20),
          const Text(
            'Current password',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordController,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Enter your current password',
              prefixIcon: Icon(Icons.lock_outline),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Type DELETE to confirm',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _confirmationController,
            autocorrect: false,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'DELETE',
              prefixIcon: Icon(Icons.edit_outlined),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SettingsSection({
    required this.icon,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
        side: const BorderSide(color: AppColors.disabled),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 12),
              child: Row(
                children: [
                  Icon(icon, size: 22, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ListTileTheme(
              data: const ListTileThemeData(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 4,
                ),
                titleTextStyle: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                subtitleTextStyle: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              child: Column(children: children),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
