import '../../app/web_paths.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/classification_provider.dart';

import '../../app/theme.dart';
import '../../screens/classification/classification_screen.dart';
import '../../screens/history/history_screen.dart';
import '../../screens/settings/settings_screen.dart';

import 'app_sidebar.dart';
import '../../screens/seaweed_guide/seaweed_guide_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key, this.initialPath});
  final String? initialPath;

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Reparent the live pages when switching between sidebar and drawer.
  final _pagesKey = GlobalKey();
  final _guideNavigator = GlobalKey<NavigatorState>();
  late int _selectedIndex;
  int? _historyRecordId;
  bool _restoreGuide = true;

  static const double _desktopBreakpoint = 1000;

  @override
  void initState() {
    super.initState();
    _selectedIndex = WebPaths.tabAt(widget.initialPath);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_selectedIndex != 1) WebPaths.show(WebPaths.tabs[_selectedIndex]);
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
      _restoreGuide = false;
      _selectedIndex = index;
      _historyRecordId = recordId;
    });

    WebPaths.show(WebPaths.tabs[index]);
    if (closeDrawer) {
      _scaffoldKey.currentState?.closeDrawer();
    }
  }

  Widget _buildCurrentPage() {
    // Keep the selected image and report alive while changing preferences.
    final active = _selectedIndex == 0;
    return Stack(
      key: _pagesKey,
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: !active,
          child: TickerMode(
            enabled: active,
            child: const ClassificationScreen(),
          ),
        ),
        if (!active) _buildSecondaryPage(),
      ],
    );
  }

  Widget _buildSecondaryPage() {
    switch (_selectedIndex) {
      case 1:
        // Keep detail routes within the dashboard content area.
        return NavigatorPopHandler<void>(
          onPopWithResult: (_) => _guideNavigator.currentState?.pop(),
          child: Navigator(
            key: _guideNavigator,
            reportsRouteUpdateToEngine: true,
            initialRoute: WebPaths.guide,
            onGenerateInitialRoutes: (_, name) => [
              MaterialPageRoute<void>(
                settings: RouteSettings(name: name),
                builder: (_) => SeaweedGuideScreen(
                  initialPath: _restoreGuide ? widget.initialPath : null,
                ),
              ),
            ],
          ),
        );

      case 2:
        return HistoryScreen(initialRecordId: _historyRecordId);

      case 3:
        return const SettingsScreen();

      default:
        throw StateError("Unknown dashboard page");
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
          return _buildDesktopLayout(context);
        }

        return _buildCompactLayout(context);
      },
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: colors.canvas,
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
              color: colors.canvas,
              child: SafeArea(child: _buildCurrentPage()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactLayout(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: colors.canvas,

      drawer: Drawer(
        width: 280,
        backgroundColor: colors.isLight ? colors.sidebar : AppColors.sidebar,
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
        backgroundColor: colors.isLight ? colors.sidebar : AppColors.sidebar,
        foregroundColor: colors.heading,
        titleSpacing: 4,
        title: Row(
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                children: [
                  TextSpan(
                    text: 'g',
                    style: TextStyle(color: colors.heading),
                  ),
                  TextSpan(
                    text: 'US',
                    style: TextStyle(color: colors.primary),
                  ),
                  TextSpan(
                    text: 'o',
                    style: TextStyle(color: colors.heading),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            Container(width: 1, height: 20, color: colors.panelBorder),

            const SizedBox(width: 12),

            Text(
              _currentPageTitle(),
              style: TextStyle(
                color: colors.heading,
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
          color: colors.canvas,
          child: _buildCurrentPage(),
        ),
      ),
    );
  }
}
