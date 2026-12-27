import '../../widgets/common/skeleton_box.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../widgets/common/loading_state.dart';
import '../../widgets/common/status_banner.dart';
import '../../widgets/landing/landing_background.dart';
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
    return const LandingBackground.workspace(child: _SettingsContent());
  }
}

class _SettingsContent extends StatelessWidget {
  const _SettingsContent();
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsProvider>();

    return SingleChildScrollView(
      child: PageContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.settings_outlined, size: 32, color: colors.primary),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: colors.heading,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Choose what appears in your results and manage your account.',
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: colors.description,
              ),
            ),
            const SizedBox(height: 24),
            _SettingsSection(
              title: 'Appearance',
              icon: Icons.palette_outlined,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (settings.restoringAppearance)
                        Semantics(
                          label: 'Loading appearance',
                          child: Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              SkeletonBox(width: 92, height: 48),
                              SkeletonBox(width: 92, height: 48),
                              SkeletonBox(width: 108, height: 48),
                            ],
                          ),
                        )
                      else
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            for (final (mode, label, icon) in const [
                              (
                                ThemeMode.light,
                                'Light',
                                Icons.light_mode_outlined,
                              ),
                              (
                                ThemeMode.dark,
                                'Dark',
                                Icons.dark_mode_outlined,
                              ),
                              (
                                ThemeMode.system,
                                'System',
                                Icons.brightness_auto_outlined,
                              ),
                            ])
                              ChoiceChip(
                                avatar: Icon(
                                  icon,
                                  size: 19,
                                  color: settings.themeMode == mode
                                      ? colors.primary
                                      : colors.description,
                                ),
                                label: Text(label),
                                labelStyle: TextStyle(
                                  color: settings.themeMode == mode
                                      ? colors.primary
                                      : colors.heading,
                                  fontWeight: FontWeight.w600,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                selected: settings.themeMode == mode,
                                selectedColor: colors.selection,
                                backgroundColor: colors.surface,
                                side: BorderSide(
                                  color: settings.themeMode == mode
                                      ? colors.primary
                                      : colors.panelBorder,
                                ),
                                onSelected: (selected) async {
                                  if (!selected) return;
                                  final saved = await settings.setThemeMode(
                                    mode,
                                  );
                                  if (!saved && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Appearance changed for this session. Browser storage is unavailable.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                          ],
                        ),
                      const SizedBox(height: 8),
                      Text(
                        'System follows your device appearance. Your choice is saved in this browser.',
                        style: TextStyle(color: colors.description),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _SettingsSection(
              title: 'Result display',
              icon: Icons.visibility_outlined,
              children: [
                SwitchListTile(
                  value: settings.showConfidence,
                  onChanged: settings.setShowConfidence,
                  activeThumbColor: colors.isLight ? null : colors.primary,
                  title: Text('Show confidence'),
                  subtitle: Text(
                    'Show how confident the model is in the quality grade.',
                  ),
                ),
                Divider(
                  color: colors.separator,
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                ),
                SwitchListTile(
                  value: settings.showImageQuality,
                  onChanged: settings.setShowImageQuality,
                  activeThumbColor: colors.isLight ? null : colors.primary,
                  title: Text('Show image quality'),
                  subtitle: Text(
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
                  activeThumbColor: colors.isLight ? null : colors.primary,
                  title: Text('Confirm before discarding results'),
                  subtitle: Text(
                    'Ask before discarding an unsaved result to upload another photo.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _buildAboutSection(context),
            const SizedBox(height: 24),
            Material(
              color: colors.isLight
                  ? colors.errorContainer
                  : const Color(0xFF281718),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.large),
                side: BorderSide(color: Color(0x88EF5757)),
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

  Widget _buildAboutSection(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _SettingsSection(
      title: 'About',
      icon: Icons.info_outline,
      children: [
        ListTile(
          leading: Icon(Icons.eco_outlined, color: colors.primary),
          title: Text(
            'gUSo',
            style: TextStyle(
              color: colors.heading,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            'Seaweed-Guso Quality Classification Using Image Processing',
            style: TextStyle(color: colors.description),
          ),
        ),
        Divider(color: colors.separator, height: 1, indent: 20, endIndent: 20),
        ListTile(
          leading: Icon(Icons.info_outline, color: colors.primary),
          title: Text(
            'Platform',
            style: TextStyle(
              color: colors.heading,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            'Flutter Web',
            style: TextStyle(color: colors.description),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: colors.selection,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Active',
              style: TextStyle(
                color: colors.primary,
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
  String? _deleteError;

  Future<void> _onDeletePressed() async {
    if (_isDeleting) return;

    final password = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DeleteAccountConfirmationDialog(),
    );

    if (!mounted || password == null) return;
    setState(() {
      _deleteError = null;
      _isDeleting = true;
    });

    bool serverConfirmedDeletion = false;
    try {
      if (!AuthService.hasAccessToken) {
        _notify('Please log in again to manage your account.');
        return;
      }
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

      final responseData = jsonDecode(response.body);
      if (response.statusCode != 200 ||
          responseData is! Map ||
          responseData['deleted'] != true) {
        final detail = responseData is Map ? responseData['detail'] : null;
        _notify(switch (detail) {
          'Current password is incorrect.' ||
          'Incorrect password. Account was not deleted.' =>
            'Incorrect password. Your account was not deleted.',
          'Account is no longer available.' =>
            'This account is no longer available.',
          _ when response.statusCode == 401 =>
            'Please log in again to manage your account.',
          _ => _unconfirmed,
        });
        return;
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
      _notify('Check your connection. $_unconfirmed');
    } catch (_) {
      if (serverConfirmedDeletion) {
        _notify(
          'Your account was deleted on the server, but browser sign-out '
          "did not finish. Clear this site's stored data before reuse.",
        );
      } else {
        _notify(_unconfirmed);
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  static const _unconfirmed =
      'We could not confirm deletion. Check whether your account still exists before trying again.';

  void _notify(String message) {
    if (!mounted) return;
    setState(() => _deleteError = message);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _deleteError != null) {
        Scrollable.ensureVisible(context, alignment: 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          enabled: !_isDeleting,
          leading: _isDeleting
              ? const BusyIcon()
              : Icon(Icons.delete_forever_outlined, color: colors.error),
          title: Text(
            _isDeleting ? 'Deleting account...' : 'Delete account',
            style: TextStyle(color: colors.error, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            'Permanently remove your account, saved classifications, and images.',
            style: TextStyle(color: colors.description),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: colors.description,
          ),
          onTap: _isDeleting ? null : _onDeletePressed,
        ),
        if (_deleteError != null)
          StatusBanner(
            kind: StatusKind.error,
            message: _deleteError!,
            onDismiss: () => setState(() => _deleteError = null),
          ),
      ],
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
    final colors = Theme.of(context).colorScheme;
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
          Text(
            'This action cannot be undone. Your account, all saved '
            'classification results, and stored photos will be '
            'permanently removed from the active database.',
            style: TextStyle(color: colors.description, height: 1.5),
          ),
          const SizedBox(height: 20),
          Text('Current password', style: TextStyle(color: colors.heading)),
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
          Text(
            'Type DELETE to confirm',
            style: TextStyle(color: colors.heading),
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
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      elevation: colors.isLight ? 4 : 0,
      shadowColor: colors.isLight ? const Color(0x40124D30) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
        side: BorderSide(color: colors.panelBorder),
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
                  Icon(icon, size: 22, color: colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: colors.heading,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ListTileTheme(
              data: ListTileThemeData(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 4,
                ),
                titleTextStyle: TextStyle(
                  color: colors.heading,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                subtitleTextStyle: TextStyle(
                  color: colors.description,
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
