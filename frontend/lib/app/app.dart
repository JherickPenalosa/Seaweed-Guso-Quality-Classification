import '../widgets/common/skeleton_box.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme.dart';
import '../widgets/common/connection_notice.dart';
import '../widgets/common/guso_logo.dart';
import '../widgets/common/loading_state.dart';

import '../providers/classification_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/seaweed_language_provider.dart';
import '../providers/connectivity_provider.dart';

import '../screens/home/home_screen.dart';

import '../screens/landing/landing_screen.dart';
import '../services/auth_service.dart';

class GusoApp extends StatelessWidget {
  const GusoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ClassificationProvider()),

        ChangeNotifierProvider(
          create: (_) => SettingsProvider()..restoreAppearance(),
        ),

        ChangeNotifierProvider(create: (_) => SeaweedLanguageProvider()),

        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
      ],
      child: ThemedApp(
        home: const _SessionGate(),
        builder: (_, child) => ConnectionNotice(child: child!),
        // Start with one public root, even when Chrome restores an auth URL.
        // The session gate decides whether to resume that URL or the workspace.
        onGenerateInitialRoutes: (name) => [
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/'),
            builder: (_) => _SessionGate(initialPath: Uri.tryParse(name)?.path),
          ),
        ],
      ),
    );
  }
}

class ThemedApp extends StatelessWidget {
  const ThemedApp({
    super.key,
    required this.home,
    this.onGenerateInitialRoutes,
    this.builder,
  });

  final Widget home;
  final TransitionBuilder? builder;
  final InitialRouteListFactory? onGenerateInitialRoutes;

  @override
  Widget build(BuildContext context) {
    final mode = context.select<SettingsProvider, ThemeMode>(
      (s) => s.themeMode,
    );
    return MaterialApp(
      title: 'gUSo',
      builder: builder,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: mode,
      themeAnimationDuration: Duration.zero,
      routes: {'/': (_) => home},
      onGenerateInitialRoutes: onGenerateInitialRoutes,
    );
  }
}

/// Direct users to the landing page unless a restored JWT is accepted by
/// FastAPI. The token's presence alone is never sufficient.
class _SessionGate extends StatefulWidget {
  const _SessionGate({this.initialPath});
  final String? initialPath;

  @override
  State<_SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<_SessionGate> {
  late final Future<bool> _sessionCheck = _restoreAndValidate();

  Future<bool> _restoreAndValidate() async {
    try {
      final hasStoredSession = await AuthService.restoreSession();
      if (!hasStoredSession) return false;
      if (!mounted) return false;
      return await const AuthService().validateSession(
        onHistory: (body) {
          if (mounted) {
            context.read<ClassificationProvider>().restoreHistory(body);
          }
        },
      );
    } catch (error) {
      // Fail closed when the server is unavailable. AuthService keeps the
      // token on transient errors, so it can be checked on a later refresh.
      debugPrint('Unable to validate saved login session: $error');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _sessionCheck,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GusoLogo(),
                    SizedBox(height: 12),
                    SkeletonBox(width: 240, height: 12),
                    SizedBox(height: 8),
                    SkeletonBox(width: 160, height: 12),
                    SizedBox(height: 16),
                    LoadingState(
                      compact: true,
                      title: 'Checking your session...',
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return snapshot.data == true
            ? HomeScreen(initialPath: widget.initialPath)
            : LandingScreen(initialPath: widget.initialPath);
      },
    );
  }
}
