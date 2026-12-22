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
    const HistoryScreen(),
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
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'Discard classification?',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: Text(
            camera
                ? 'Taking a new photo will replace your unsaved result. Canceling the camera will keep it.'
                : 'You have an unsaved classification result. '
                      'Leaving this page will discard the current result.',
            style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Stay'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(
                camera ? 'Take photo' : 'Discard',
                style: const TextStyle(color: AppColors.error),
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
      bottomNavigationBar: Material(
        color: AppColors.surfaceDark,
        child: SafeArea(
          top: false,
          child: Stack(
            children: [
              const Positioned.fill(
                top: 10,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      top: BorderSide(color: AppColors.borderLight),
                    ),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _tab(0, 'Classify', Icons.image_search_rounded),
                  _tab(1, 'Guide', Icons.menu_book_rounded),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      elevation: 5,
                      shadowColor: Colors.black,
                      color: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                        side: const BorderSide(
                          color: AppColors.surfaceDark,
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
                        icon: const Icon(
                          Icons.camera_alt_rounded,
                          size: 29,
                          color: AppColors.background,
                        ),
                      ),
                    ),
                  ),
                  _tab(2, 'History', Icons.history_rounded),
                  _tab(3, 'Settings', Icons.settings_outlined),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(int index, String label, IconData icon) {
    final selected = index == _selectedIndex;
    final color = selected ? AppColors.primary : AppColors.textSecondary;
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
                          ? AppColors.primaryDark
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
