import '../../widgets/common/busy_indicator.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/classification_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/mobile_auth_service.dart';
import '../../widgets/guso_background.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final light = context.select<SettingsProvider, bool>((s) => s.lightMode);
    return Theme(
      data: light ? AppTheme.lightTheme : Theme.of(context),
      child: _SettingsContent(light),
    );
  }
}

class _SettingsContent extends StatelessWidget {
  const _SettingsContent(this.light);
  final bool light;
  ColorScheme get palette => AppTheme.lightTheme.colorScheme;
  Color get _ink => light ? palette.onSurface : AppColors.textPrimary;
  Color get _muted =>
      light ? palette.onSurfaceVariant : AppColors.textSecondary;
  Color get _border => light ? palette.outlineVariant : AppColors.borderLight;
  Color get _surface => light ? palette.surface : AppColors.surface;
  Color get _green => light ? palette.primary : AppColors.primary;
  Color get _track => light ? palette.primary : AppColors.primaryDark;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    final name = context.watch<AuthProvider>().firstName;
    return Scaffold(
      body: GusoBackground(
        light: light,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.settings_outlined, color: _green, size: 28),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Settings',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 28,
                        letterSpacing: -.6,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Choose what appears in your results and manage your account.',
                style: TextStyle(fontSize: 15, color: _muted, height: 1.45),
              ),
              const SizedBox(height: 20),
              _section(Icons.brightness_6_outlined, 'Appearance', [
                _preference(
                  'Light mode',
                  'Use a brighter appearance on this device.',
                  settings.lightMode,
                  (value) async {
                    final saved = await settings.setLightMode(value);
                    if (!saved && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Could not save appearance for next time.',
                          ),
                        ),
                      );
                    }
                  },
                ),
              ]),
              _section(Icons.visibility_outlined, 'Result display', [
                _preference(
                  'Show confidence',
                  'Show how confident the model is in the quality grade.',
                  settings.showConfidence,
                  settings.setShowConfidence,
                ),
                Divider(height: 1, color: _border),
                _preference(
                  'Show image quality',
                  'Show photo quality, brightness, contrast, and sharpness.',
                  settings.showImageQuality,
                  settings.setShowImageQuality,
                ),
              ]),
              _section(Icons.tune_rounded, 'Classification', [
                _preference(
                  'Confirm before discarding results',
                  'Ask before leaving Classify with an unsaved result.',
                  settings.confirmBeforeDiscard,
                  settings.setConfirmBeforeDiscard,
                ),
              ]),
              _section(Icons.person_outline_rounded, 'Account', [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Log out', style: _title),
                  subtitle: Text(
                    name.isEmpty
                        ? 'Sign out on this device.'
                        : 'Signed in as $name',
                    style: _body,
                  ),
                  trailing: Icon(Icons.logout_rounded, color: _green),
                  onTap: () => _showLogoutDialog(context),
                ),
              ]),
              _section(Icons.info_outline_rounded, 'About', [
                const SizedBox(height: 10),
                Text('gUSo Mobile', style: _title),
                const SizedBox(height: 4),
                Text(
                  'Assess guso quality from a photo, explore the seaweed guide, and revisit saved results.',
                  style: _body,
                ),
                const SizedBox(height: 8),
              ]),
              Material(
                color: light
                    ? const Color(0xFFFFF3F1)
                    : const Color(0xFF2B1919),
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  side: BorderSide(
                    color: light
                        ? const Color(0xFFE7B6AF)
                        : const Color(0xFF894441),
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  title: Text(
                    'Delete account',
                    style: TextStyle(
                      color: _danger,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Permanently remove your account, saved results, and photos.',
                    style: _body,
                  ),
                  trailing: Icon(Icons.delete_outline_rounded, color: _danger),
                  onTap: () => _showDeleteAccountDialog(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color get _danger => light ? palette.error : const Color(0xFFFFA49A);
  TextStyle get _title =>
      TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _ink);
  TextStyle get _body => TextStyle(fontSize: 14, height: 1.4, color: _muted);

  Widget _section(IconData icon, String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: _surface,
        elevation: light ? 4 : 0,
        shadowColor: light ? const Color(0x40124D30) : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large),
          side: BorderSide(color: _border),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Row(
                  children: [
                    Icon(icon, size: 22, color: _green),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  Widget _preference(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      activeThumbColor: light ? Colors.white : _green,
      activeTrackColor: _track,
      title: Text(title, style: _title),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(subtitle, style: _body),
      ),
      value: value,
      onChanged: onChanged,
    );
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          scrollable: true,
          backgroundColor: _surface,
          title: Text('Log out?', style: TextStyle(color: _ink)),
          content: Text(
            'You will return to the login screen.',
            style: TextStyle(color: _muted),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text('Log out', style: TextStyle(color: _green)),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !context.mounted) {
      return;
    }

    context.read<AuthProvider>().logout();
  }

  Future<void> _showDeleteAccountDialog(BuildContext context) async {
    String password = '';

    bool isDeleting = false;
    bool hidePassword = true;
    String? errorMessage;

    try {
      final deleted = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              Future<void> submitDeletion() async {
                if (isDeleting) return;

                if (password.isEmpty) {
                  setDialogState(() {
                    errorMessage = 'Enter your current password.';
                  });
                  return;
                }

                final token = MobileAuthService.accessToken;

                if (token == null || token.isEmpty) {
                  setDialogState(() {
                    errorMessage =
                        'Your session has expired. '
                        'Please log in again.';
                  });
                  return;
                }

                setDialogState(() {
                  isDeleting = true;
                  errorMessage = null;
                });

                bool deletionConfirmed = false;

                try {
                  final response = await http
                      .delete(
                        Uri.parse('${MobileAuthService.baseUrl}/auth/account'),
                        headers: {
                          'Authorization': 'Bearer $token',
                          'Content-Type': 'application/json',
                          'Accept': 'application/json',
                        },
                        body: jsonEncode({'password': password}),
                      )
                      .timeout(const Duration(seconds: 30));

                  if (!dialogContext.mounted) return;

                  bool succeeded = response.statusCode == 204;

                  Map<String, dynamic>? body;

                  if (response.body.isNotEmpty) {
                    try {
                      final decoded = jsonDecode(response.body);
                      if (decoded is Map) {
                        body = Map<String, dynamic>.from(decoded);
                      }
                    } catch (_) {
                      // An invalid response is not success.
                    }
                  }

                  if (response.statusCode == 200 && body?['deleted'] == true) {
                    succeeded = true;
                  }

                  if (succeeded) {
                    deletionConfirmed = true;
                    Navigator.of(dialogContext).pop(true);
                    return;
                  }

                  String message = 'Unable to delete your account.';

                  if (response.statusCode == 404 ||
                      response.statusCode == 405) {
                    message =
                        'Account deletion is not available '
                        'on this backend yet.';
                  } else if (response.statusCode == 401) {
                    message =
                        'Your session has expired or '
                        'your credentials were rejected.';
                  } else if (body?['detail'] is String) {
                    message = body!['detail'] as String;
                  }

                  setDialogState(() {
                    errorMessage = message;
                  });
                } on TimeoutException {
                  if (!dialogContext.mounted) return;

                  setDialogState(() {
                    errorMessage =
                        'The request timed out. Check '
                        'your connection before retrying.';
                  });
                } catch (_) {
                  if (!dialogContext.mounted) return;

                  setDialogState(() {
                    errorMessage =
                        'Could not reach gUSo. '
                        'Your account has not been confirmed '
                        'as deleted.';
                  });
                } finally {
                  if (!deletionConfirmed && dialogContext.mounted) {
                    setDialogState(() {
                      isDeleting = false;
                    });
                  }
                }
              }

              return PopScope(
                canPop: !isDeleting,
                child: AlertDialog(
                  scrollable: true,
                  insetPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  backgroundColor: _surface,
                  title: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: _danger),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Delete account?',
                          style: TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'This action permanently deletes '
                        'your gUSo account and its saved '
                        'classification records and images. '
                        'It cannot be undone.',
                        style: TextStyle(color: _muted, height: 1.5),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        'Current gUSo password',
                        style: TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 8),

                      TextField(
                        onChanged: (value) => password = value,
                        enabled: !isDeleting,
                        obscureText: hidePassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) {
                          submitDeletion();
                        },
                        style: TextStyle(color: _ink),
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: hidePassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: isDeleting
                                ? null
                                : () {
                                    setDialogState(() {
                                      hidePassword = !hidePassword;
                                    });
                                  },
                            icon: Icon(
                              hidePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),

                      if (errorMessage != null) ...[
                        const SizedBox(height: 14),

                        Text(
                          errorMessage!,
                          style: TextStyle(color: _danger, fontSize: 13),
                        ),
                      ],
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: isDeleting
                          ? null
                          : () {
                              Navigator.of(dialogContext).pop(false);
                            },
                      child: Text('Cancel'),
                    ),

                    TextButton(
                      onPressed: isDeleting ? null : submitDeletion,
                      child: isDeleting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: BusyIndicator(
                                semanticsLabel: 'Deleting account',
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'Delete account',
                              style: TextStyle(
                                color: _danger,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );

      if (deleted != true || !context.mounted) {
        return;
      }

      // Run only after the backend confirms deletion.
      context.read<ClassificationProvider>().clearHistory();
      context.read<AuthProvider>().logout();
    } finally {
      password = '';
    }
  }
}
