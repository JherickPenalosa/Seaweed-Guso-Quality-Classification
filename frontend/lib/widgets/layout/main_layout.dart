import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/classification_provider.dart';

import '../../app/theme.dart';
import '../../screens/classification/classification_screen.dart';
import '../../screens/history/history_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../landing/landing_background.dart';
import 'app_sidebar.dart';
import '../../screens/seaweed_guide/seaweed_guide_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final _guideNavigator = GlobalKey<NavigatorState>();
  int _selectedIndex = 0;
  int? _historyRecordId;

  static const double _desktopBreakpoint = 1000;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final history = context.read<ClassificationProvider>();
      if (!history.isLoadingHistory && !history.historyLoaded) {
        history.loadSavedHistory();
      }
    });
  }

  void _handleMenuSelected(
    int index, {
    bool closeDrawer = false,
    int? recordId,
  }) {
    if (index == 1 && _selectedIndex == 1) {
      _guideNavigator.currentState?.popUntil((route) => route.isFirst);
    }
    setState(() {
      _selectedIndex = index;
      _historyRecordId = recordId;
    });

    if (closeDrawer) {
      _scaffoldKey.currentState?.closeDrawer();
    }
  }

  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 1:
        // Keep detail routes within the dashboard content area.
        return NavigatorPopHandler<void>(
          onPopWithResult: (_) => _guideNavigator.currentState?.pop(),
          child: Navigator(
            key: _guideNavigator,
            initialRoute: '/',
            onGenerateRoute: (settings) => MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const SeaweedGuideScreen(),
            ),
          ),
        );

      case 2:
        return HistoryScreen(initialRecordId: _historyRecordId);

      case 3:
        return const LandingBackground(child: SettingsScreen());

      case 0:
      default:
        return const ClassificationScreen();
    }
  }

  String _currentPageTitle() {
    switch (_selectedIndex) {
      case 1:
        return 'Seaweed Guide';

      case 2:
        return 'History';

      case 3:
        return 'Settings';

      case 0:
      default:
        return 'Classify';
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= _desktopBreakpoint;

        if (isDesktop) {
          return _buildDesktopLayout();
        }

        return _buildCompactLayout();
      },
    );
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSidebar(
            selectedIndex: _selectedIndex,
            onRecordSelected: (id) =>
                _handleMenuSelected(2, recordId: id, closeDrawer: false),
            onMenuSelected: (index) {
              _handleMenuSelected(index);
            },
          ),

          Expanded(
            child: Container(
              color: AppColors.background,
              child: SafeArea(child: _buildCurrentPage()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactLayout() {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,

      drawer: Drawer(
        width: 280,
        backgroundColor: AppColors.sidebar,
        child: SafeArea(
          child: AppSidebar(
            selectedIndex: _selectedIndex,
            onRecordSelected: (id) =>
                _handleMenuSelected(2, recordId: id, closeDrawer: true),
            onMenuSelected: (index) {
              _handleMenuSelected(index, closeDrawer: true);
            },
          ),
        ),
      ),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.sidebar,
        foregroundColor: AppColors.textPrimary,
        titleSpacing: 4,
        title: Row(
          children: [
            RichText(
              text: const TextSpan(
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                children: [
                  TextSpan(
                    text: 'g',
                    style: TextStyle(color: Colors.white),
                  ),
                  TextSpan(
                    text: 'US',
                    style: TextStyle(color: AppColors.primary),
                  ),
                  TextSpan(
                    text: 'o',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            Container(width: 1, height: 20, color: AppColors.disabled),

            const SizedBox(width: 12),

            Text(
              _currentPageTitle(),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: AppColors.background,
          child: _buildCurrentPage(),
        ),
      ),
    );
  }
}
