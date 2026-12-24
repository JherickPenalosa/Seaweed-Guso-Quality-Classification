import '../../app/web_paths.dart';

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../widgets/seaweed_guide/guide_page.dart';
import '../../screens/seaweed_guide/seaweed_guide_screen.dart';

import '../../widgets/landing/landing_about.dart';
import '../../widgets/landing/landing_footer.dart';
import '../../widgets/landing/landing_hero.dart';
import '../../widgets/landing/landing_how_it_works.dart';
import '../../widgets/landing/landing_navbar.dart';
import '../../widgets/landing/landing_seaweed_guide_preview.dart';

import 'auth_screen.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key, this.initialPath});

  final String? initialPath;

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  static const double _desktopBreakpoint = 1200;
  static const double _mobileBreakpoint = 768;
  static const double _maxContentWidth = 1440;
  static const double _navbarHeight = 76;

  final ScrollController _scrollController = ScrollController();

  final GlobalKey _homeKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _howItWorksKey = GlobalKey();
  final GlobalKey _seaweedGuideKey = GlobalKey();

  final _activeSection = ValueNotifier(LandingSection.home);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateSection);
    _activeSection.addListener(_reportSection);
    // Keep the public landing page behind login for Back and section links.
    final page = switch (widget.initialPath) {
      '/login' || '/forgot-password' => AuthPage.login,
      '/register' => AuthPage.register,
      _ => null,
    };
    if (page != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ModalRoute.isCurrentOf(context) == true) {
          _openAuth(page, recover: widget.initialPath == '/forgot-password');
        }
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || ModalRoute.isCurrentOf(context) != true) return;
        final path = widget.initialPath;
        if (path == WebPaths.guide || WebPaths.itemAt(path) != null) {
          _openSeaweedGuide(initialPath: path);
          return;
        }
        final key = switch (path) {
          '/about' => _aboutKey,
          '/how-it-works' => _howItWorksKey,
          '/seaweed-guide-preview' => _seaweedGuideKey,
          _ => null,
        };
        if (key != null) _scrollToSection(key);
      });
    }
  }

  void _reportSection() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ModalRoute.isCurrentOf(context) != true) return;
      WebPaths.show(switch (_activeSection.value) {
        LandingSection.home => '/',
        LandingSection.about => '/about',
        LandingSection.howItWorks => '/how-it-works',
        LandingSection.seaweedGuide => '/seaweed-guide-preview',
      });
    });
  }

  void _updateSection() {
    if (!_scrollController.hasClients) return;
    final marker =
        MediaQuery.paddingOf(context).top +
        _navbarHeight +
        _scrollController.position.viewportDimension * 0.2;
    for (final (key, section) in [
      (_seaweedGuideKey, LandingSection.seaweedGuide),
      (_howItWorksKey, LandingSection.howItWorks),
      (_aboutKey, LandingSection.about),
    ]) {
      final box = key.currentContext?.findRenderObject();
      if (box is RenderBox &&
          box.hasSize &&
          box.localToGlobal(Offset.zero).dy <= marker) {
        _activeSection.value = section;
        return;
      }
    }
    _activeSection.value = LandingSection.home;
  }

  @override
  void dispose() {
    _activeSection.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ModalRoute.isCurrentOf(context) == true) _reportSection();
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colors.canvas,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors.isLight
                ? colors.mintBackground
                : const [
                    Color.fromARGB(255, 3, 78, 3),
                    Color(0xFF0B2D0D),
                    Color(0xFF001000),
                  ],
            stops: [0.0, 0.48, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: NotificationListener<ScrollMetricsNotification>(
                  onNotification: (notification) {
                    if (notification.depth == 0) _updateSection();
                    return false;
                  },
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(top: _navbarHeight),
                    child: Column(
                      children: [
                        KeyedSubtree(
                          key: _homeKey,
                          child: LandingHero(
                            desktopBreakpoint: _desktopBreakpoint,
                            mobileBreakpoint: _mobileBreakpoint,
                            maxContentWidth: _maxContentWidth,

                            onGetStartedPressed: _openRegisterPage,

                            onExploreGuidePressed: _openSeaweedGuide,
                          ),
                        ),

                        KeyedSubtree(
                          key: _aboutKey,
                          child: const LandingAbout(
                            desktopBreakpoint: _desktopBreakpoint,
                            mobileBreakpoint: _mobileBreakpoint,
                            maxContentWidth: _maxContentWidth,
                          ),
                        ),

                        KeyedSubtree(
                          key: _howItWorksKey,
                          child: const LandingHowItWorks(
                            desktopBreakpoint: _desktopBreakpoint,
                            mobileBreakpoint: _mobileBreakpoint,
                            maxContentWidth: _maxContentWidth,
                          ),
                        ),

                        KeyedSubtree(
                          key: _seaweedGuideKey,
                          child: LandingSeaweedGuidePreview(
                            detailsNavigation: _guideNavigation(),
                            desktopBreakpoint: _desktopBreakpoint,
                            mobileBreakpoint: _mobileBreakpoint,
                            maxContentWidth: _maxContentWidth,
                            onExploreGuidePressed: _openSeaweedGuide,
                          ),
                        ),

                        _footer(),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ValueListenableBuilder<LandingSection>(
                  valueListenable: _activeSection,
                  builder: (_, section, _) => _navbar(section),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openLoginPage() => _openAuth(AuthPage.login);
  void _openRegisterPage() => _openAuth(AuthPage.register);

  void _openAuth(AuthPage page, {bool recover = false}) {
    Navigator.of(context).push(
      AuthScreen(
        page: page,
        openRecovery: recover,
        navbar: (login) => _navbar(null, login: login),
        footer: (register) => _footer(register: register),
      ).route(),
    );
  }

  void _returnToHome() {
    _scrollToSection(_homeKey);
  }

  Future<void> _scrollToSection(GlobalKey key) async {
    final sectionContext = key.currentContext;

    if (sectionContext == null || !_scrollController.hasClients) {
      return;
    }

    final renderObject = sectionContext.findRenderObject();

    if (renderObject is! RenderBox) {
      return;
    }

    final sectionPosition = renderObject.localToGlobal(Offset.zero).dy;

    final targetOffset =
        _scrollController.offset + sectionPosition - _navbarHeight - 12;

    final safeOffset = targetOffset.clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );

    await _scrollController.animateTo(
      safeOffset,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeInOutCubic,
    );
  }

  // Public guide and account pages may be one or two routes above this landing page.
  void _returnToLanding(VoidCallback action) {
    final route = ModalRoute.of(context);
    if (route == null) return;
    if (!route.isCurrent) {
      Navigator.of(context).popUntil((entry) => entry == route);
    }
    action();
  }

  Widget _navbar(LandingSection? section, {VoidCallback? login}) {
    return Builder(
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        return Container(
          height: _navbarHeight,
          decoration: BoxDecoration(
            color: colors.isLight ? Colors.white : colors.canvas,
            boxShadow: colors.isLight
                ? const [
                    BoxShadow(
                      color: Color(0x10124D30),
                      offset: Offset(0, 3),
                      blurRadius: 14,
                    ),
                  ]
                : null,
            border: Border(
              bottom: BorderSide(
                color: colors.panelBorder.withValues(alpha: 0.55),
              ),
            ),
          ),
          child: LandingNavbar(
            activeSection: section,
            desktopBreakpoint: _desktopBreakpoint,
            mobileBreakpoint: _mobileBreakpoint,
            maxContentWidth: _maxContentWidth,
            onHomePressed: () => _returnToLanding(_returnToHome),
            onAboutPressed: () =>
                _returnToLanding(() => _scrollToSection(_aboutKey)),
            onHowItWorksPressed: () =>
                _returnToLanding(() => _scrollToSection(_howItWorksKey)),
            onSeaweedGuidePressed: () =>
                _returnToLanding(() => _scrollToSection(_seaweedGuideKey)),
            onLoginPressed: login ?? () => _returnToLanding(_openLoginPage),
          ),
        );
      },
    );
  }

  GuideNavigation _guideNavigation() =>
      (navbar: _navbar(LandingSection.seaweedGuide), footer: _footer());

  Widget _footer({VoidCallback? register}) {
    return LandingFooter(
      desktopBreakpoint: _desktopBreakpoint,
      mobileBreakpoint: _mobileBreakpoint,
      maxContentWidth: _maxContentWidth,
      onHomePressed: () => _returnToLanding(_returnToHome),
      onAboutPressed: () => _returnToLanding(() => _scrollToSection(_aboutKey)),
      onHowItWorksPressed: () =>
          _returnToLanding(() => _scrollToSection(_howItWorksKey)),
      onSeaweedGuidePressed: () =>
          _returnToLanding(() => _scrollToSection(_seaweedGuideKey)),
      onGetStartedPressed:
          register ?? () => _returnToLanding(_openRegisterPage),
    );
  }

  void _openSeaweedGuide({String? initialPath}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: WebPaths.guide),
        builder: (context) => Scaffold(
          backgroundColor: Theme.of(context).colorScheme.canvas,
          body: SafeArea(
            child: SeaweedGuideScreen(
              initialPath: initialPath,
              navigation: _guideNavigation(),
            ),
          ),
        ),
      ),
    );
  }
}
