import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../providers/classification_provider.dart';
import '../../providers/settings_provider.dart';
import '../../screens/classification/classification_screen.dart';
import '../../screens/history/history_screen.dart';
import '../../screens/seaweed_guide/seaweed_guide_screen.dart';
import '../../screens/settings/settings_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key, this.imagePicker});
  final ImagePicker? imagePicker;

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final _classify = GlobalKey<ClassificationScreenState>();
  int _selectedIndex = 0;

  List<Widget> get _pages => [
    TickerMode(
      enabled: _selectedIndex == 0,
      child: ClassificationScreen(
        key: _classify,
        imagePicker: widget.imagePicker,
      ),
    ),
    const SeaweedGuideScreen(),
    HistoryScreen(onClassify: () => _onDestinationSelected(0)),
    const SettingsScreen(),
  ];

  Future<void> _onDestinationSelected(int index) async {
    if (index == _selectedIndex) {
      return;
    }

    final classificationProvider = context.read<ClassificationProvider>();

    final settingsProvider = context.read<SettingsProvider>();

    final leavingClassification = _selectedIndex == 0 && index != 0;

    final shouldConfirmDiscard =
        leavingClassification &&
        classificationProvider.hasUnsavedResult &&
        settingsProvider.confirmBeforeDiscard;

    if (shouldConfirmDiscard) {
      final shouldDiscard = await _showDiscardDialog();

      if (!mounted || shouldDiscard != true) {
        return;
      }

      classificationProvider.discardCurrentResult();
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _takePhoto() async {
    if (context.read<ClassificationProvider>().hasUnsavedResult &&
        context.read<SettingsProvider>().confirmBeforeDiscard) {
      final confirmed = await _showDiscardDialog(camera: true);
      if (!mounted || confirmed != true) return;
    }
    final captured = await _classify.currentState?.takePhoto();
    if (mounted && captured == true && _selectedIndex != 0) {
      setState(() => _selectedIndex = 0);
    }
  }

  Future<bool?> _showDiscardDialog({bool camera = false}) {
    final light = context.read<SettingsProvider>().lightMode;
    final colors = AppTheme.lightTheme.colorScheme;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: light ? colors.surface : AppColors.surface,
          title: Text(
            'Discard classification?',
            style: TextStyle(
              color: light ? colors.onSurface : AppColors.textPrimary,
            ),
          ),
          content: Text(
            camera
                ? 'Taking a new photo will replace your unsaved result. Canceling the camera will keep it.'
                : 'You have an unsaved classification result. '
                      'Leaving this page will discard the current result.',
            style: TextStyle(
              color: light ? colors.onSurfaceVariant : AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: Text(
                'Stay',
                style: light ? TextStyle(color: colors.primary) : null,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(
                camera ? 'Take photo' : 'Discard',
                style: TextStyle(color: light ? colors.error : AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: Selector<SettingsProvider, bool>(
        selector: (_, settings) => settings.lightMode,
        builder: (context, light, _) => Theme(
          data: light ? AppTheme.lightTheme : Theme.of(context),
          child: _navigation(light),
        ),
      ),
    );
  }

  Widget _navigation(bool light) {
    final colors = AppTheme.lightTheme.colorScheme;
    return Material(
      color: light ? colors.surface : AppColors.surface,
      elevation: light ? 8 : 0,
      shadowColor: light ? const Color(0x40124D30) : null,
      surfaceTintColor: light ? Colors.transparent : null,
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _tab(light, 0, 'Classify', Icons.image_search_rounded),
            _tab(light, 1, 'Guide', Icons.menu_book_rounded),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Material(
                elevation: 5,
                shadowColor: light ? const Color(0x80197333) : Colors.black,
                color: light ? colors.primary : AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: BorderSide(
                    color: light
                        ? colors.primaryContainer
                        : AppColors.surfaceDark,
                    width: 4,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: IconButton(
                  tooltip: 'Take photo',
                  onPressed: _takePhoto,
                  constraints: const BoxConstraints.tightFor(
                    width: 62,
                    height: 62,
                  ),
                  icon: Icon(
                    Icons.camera_alt_rounded,
                    size: 29,
                    color: light ? colors.onPrimary : AppColors.background,
                  ),
                ),
              ),
            ),
            _tab(light, 2, 'History', Icons.history_rounded),
            _tab(light, 3, 'Settings', Icons.settings_outlined),
          ],
        ),
      ),
    );
  }

  Widget _tab(bool light, int index, String label, IconData icon) {
    final selected = index == _selectedIndex;
    final colors = AppTheme.lightTheme.colorScheme;
    final active = light ? colors.primary : AppColors.primary;
    final inactive = light ? colors.onSurfaceVariant : AppColors.textSecondary;
    final color = selected ? active : inactive;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => _onDestinationSelected(index),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(3, 6, 3, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? (light
                                ? colors.primaryContainer
                                : AppColors.primaryDark)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, size: 22, color: color),
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color: color,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
