import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../app/theme.dart';
import '../../widgets/layout/page_content.dart';
import '../../widgets/common/confirmation_dialog.dart';
import '../../widgets/landing/landing_background.dart';
import '../../widgets/classification/image_upload_area.dart';

import '../../models/classification_result.dart';
import '../../widgets/classification/classification_report.dart';
import '../../widgets/classification/result_actions.dart';
import '../../models/selected_image.dart';

import 'package:provider/provider.dart';

import '../../models/classification_record.dart';
import '../../providers/classification_provider.dart';

import '../../providers/settings_provider.dart';
import '../../widgets/common/error_message.dart';
import '../../providers/connectivity_provider.dart';
import '../../widgets/common/offline_banner.dart';

import '../../services/classification_service.dart';
import '../../services/auth_service.dart';

class ClassificationScreen extends StatefulWidget {
  const ClassificationScreen({super.key});

  @override
  State<ClassificationScreen> createState() => _ClassificationScreenState();
}

class _ClassificationScreenState extends State<ClassificationScreen> {
  final ClassificationService _classificationService =
      const ClassificationService();

  SelectedImage? _selectedImage;

  bool _isAnalyzing = false;
  bool _isSaved = false;
  bool _isSaving = false;
  bool _saveFailed = false;

  ClassificationResult? _result;
  String? _errorMessage;

  bool get _hasImage => _selectedImage != null;
  bool get _hasResult => _result != null;

  // Start on a full cycle so the first slide can also swipe backwards.
  final _carouselController = PageController(
    initialPage: _carouselImages.length * 100,
  );
  Timer? _rotation;
  bool _paused = false;
  bool _reduceMotion = false;
  int _currentCarouselIndex = 0;

  static const _carouselImages = [
    'assets/images/carousel/carousel_1.jpg',
    'assets/images/carousel/carousel_2.jpg',
    'assets/images/carousel/carousel_3.jpg',
    'assets/images/carousel/carousel_4.jpg',
    'assets/images/carousel/carousel_5.jpg',
    'assets/images/carousel/carousel_6.jpg',
    'assets/images/carousel/carousel_7.jpg',
  ];

  void _handleImageChanged(SelectedImage? image) {
    if (_isSaving) return;
    setState(() {
      _selectedImage = image;
      _result = null;
      _isSaved = false;
      _isSaving = false;
      _saveFailed = false;
      _errorMessage = null;
    });

    context.read<ClassificationProvider>().setUnsavedResult(false);
    context.read<ClassificationProvider>().clearSelectedRecord();
  }

  void _uploadNext() {
    if (_isSaving) return;
    final settings = context.read<SettingsProvider>();

    if (_result?.canSave == true &&
        !_isSaved &&
        settings.confirmBeforeDiscard) {
      _showUnsavedWarning();
      return;
    }

    _resetClassification();
  }

  // Persist the classification in PostgreSQL before updating the local UI.
  Future<void> _saveResult() async {
    if (!_hasResult || _isSaved || _isSaving || _selectedImage == null) return;

    final image = _selectedImage!;
    final result = _result!;
    if (!result.canSave) return;
    final classificationId = result.classificationId!;

    if (!AuthService.hasAccessToken) {
      setState(() {
        _saveFailed = true;
        _errorMessage = 'Your login session is missing. Please log in again.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _saveFailed = false;
      _errorMessage = null;
    });

    try {
      // Use the same environment-configurable backend URL as image classification.
      const baseUrl = String.fromEnvironment(
        'GUSO_API_BASE_URL',
        defaultValue: 'http://127.0.0.1:8000',
      );
      final response = await http
          .post(
            Uri.parse('$baseUrl/classifications/$classificationId/save'),
            headers: AuthService.authorizationHeaders,
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 401) {
        throw Exception('Your session expired. Please log in again.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        String detail = 'Server returned HTTP ${response.statusCode}.';
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map && decoded['detail'] is String) {
            detail = decoded['detail'] as String;
          }
        } on FormatException {
          // Keep the safe status-code message for non-JSON responses.
        }
        throw Exception(detail);
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map ||
          decoded['is_saved'] != true ||
          decoded['classification_id'] != classificationId) {
        throw const FormatException(
          'The backend did not confirm saving this classification.',
        );
      }

      if (!mounted) return;

      // The server ID—not a temporary timestamp—is the history record ID.
      final record = ClassificationRecord(
        id: classificationId.toString(),
        fileName: image.fileName,
        imageBytes: image.bytes,
        result: result,
        createdAt: DateTime.now(),
      );
      context.read<ClassificationProvider>().addRecord(record);
      context.read<ClassificationProvider>().setUnsavedResult(false);

      setState(() {
        _isSaved = true;
        _saveFailed = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Classification saved to History.')),
      );
    } catch (error) {
      if (!mounted) return;
      final message = error
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('FormatException: ', '');
      setState(() {
        _saveFailed = true;
        _errorMessage = 'Could not save classification: $message';
      });
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _resetClassification() {
    if (_isSaving) return;
    setState(() {
      _selectedImage = null;
      _result = null;
      _isSaved = false;
      _isAnalyzing = false;
      _isSaving = false;
      _saveFailed = false;
      _errorMessage = null;
    });

    context.read<ClassificationProvider>().setUnsavedResult(false);

    context.read<ClassificationProvider>().clearSelectedRecord();
  }

  Future<void> _showUnsavedWarning() async {
    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => ConfirmationDialog(
        title: 'Discard unsaved result?',
        icon: Icons.warning_amber_rounded,
        content: Text(
          'Uploading another image will discard this result. Cancel to return and save it to History.',
        ),
        action: 'Discard result',
        destructive: true,
        onConfirm: () => Navigator.pop(dialogContext, true),
      ),
    );

    if (shouldContinue == true) {
      _resetClassification();
    }
  }

  Future<void> _classifyImage() async {
    final connectivity = context.read<ConnectivityProvider>();

    if (connectivity.isOffline) {
      setState(() {
        _errorMessage =
            'No internet connection. Connect to the internet '
            'and try classification again.';
      });

      return;
    }

    if (!_hasImage || _isAnalyzing || _isSaving) {
      return;
    }

    final image = _selectedImage;

    if (image == null) {
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _result = null;
      _errorMessage = null;
    });

    try {
      final result = await _classificationService.classifyImage(image);

      if (!mounted) {
        return;
      }

      setState(() {
        _result = result;
      });

      context.read<ClassificationProvider>().setUnsavedResult(result.canSave);
    } on ClassificationServiceException catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        switch (e.type) {
          case ClassificationFailureType.invalidImage:
            _errorMessage =
                'The selected image could not be processed. '
                'Please upload a valid PNG, JPG, or JPEG image.';
            break;

          case ClassificationFailureType.serviceUnavailable:
            _errorMessage =
                'The classification service is currently unavailable. '
                'Please try again later.';
            break;

          case ClassificationFailureType.requestTimeout:
            _errorMessage =
                'The classification request took too long. '
                'Please check your connection and try again.';
            break;

          case ClassificationFailureType.serverError:
            _errorMessage =
                'The server encountered an error while processing the image. '
                'Please try again.';
            break;

          case ClassificationFailureType.unknown:
            _errorMessage =
                'An unexpected classification error occurred. '
                'Please try again.';
            break;
        }
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage =
            'Unable to classify this image. '
            'Please try again or upload another image.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  Widget _buildWelcomeSection(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final intro = LayoutBuilder(
      builder: (context, bounds) {
        final large = bounds.maxWidth >= 380;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueListenableBuilder<String?>(
              valueListenable: AuthService.displayNameListenable,
              builder: (context, name, _) {
                final firstName =
                    name?.trim().split(RegExp(r'\s+')).first ?? '';
                return Text(
                  firstName.isEmpty
                      ? 'Welcome back'
                      : 'Welcome back, $firstName',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: large ? 20 : 17,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Text(
              'Classify Guso quality',
              style: TextStyle(
                color: colors.heading,
                fontSize: (bounds.maxWidth * .097).clamp(30.0, 44.0).toDouble(),
                fontWeight: FontWeight.bold,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _isAnalyzing
                  ? 'Analyzing your photo. Please wait while we process the image.'
                  : _hasResult
                  ? 'Review your result below.'
                  : _hasImage
                  ? 'Check your photo below, then select Classify.'
                  : 'Upload a photo of your guso to see its quality grade, color, and texture.',
              style: TextStyle(
                color: colors.description,
                fontSize: large ? 18 : 16,
                height: 1.5,
              ),
            ),
          ],
        );
      },
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final slides = ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: _buildCarouselSection(context),
        );
        if (constraints.maxWidth < 780) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              intro,
              const SizedBox(height: 20),
              Center(child: slides),
            ],
          );
        }
        return Row(
          children: [
            Expanded(flex: 4, child: intro),
            const SizedBox(width: 32),
            Expanded(
              flex: 6,
              child: Align(alignment: Alignment.centerRight, child: slides),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCarouselSection(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.large),
                    boxShadow: colors.panelShadow,
                  ),
                  child: AspectRatio(
                    aspectRatio: 1600 / 700,
                    child: PageView.builder(
                      controller: _carouselController,

                      onPageChanged: (index) {
                        setState(() {
                          _currentCarouselIndex =
                              index % _carouselImages.length;
                          _scheduleRotation();
                        });
                      },
                      itemBuilder: (context, index) {
                        return Image.asset(
                          _carouselImages[index % _carouselImages.length],
                          semanticLabel:
                              'Slide ${index % _carouselImages.length + 1} of ${_carouselImages.length}',
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: colors.inset,
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.image_not_supported_outlined,
                                      color: colors.muted,
                                      size: 42,
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      'Carousel image unavailable',
                                      style: TextStyle(color: colors.muted),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),

                Positioned(
                  left: constraints.maxWidth < 400 ? 4 : 12,
                  child: _buildCarouselArrow(
                    icon: Icons.chevron_left,
                    onPressed: _previousCarouselImage,
                  ),
                ),

                Positioned(
                  right: constraints.maxWidth < 400 ? 4 : 12,
                  child: _buildCarouselArrow(
                    icon: Icons.chevron_right,
                    onPressed: _nextCarouselImage,
                  ),
                ),
              ],
            );
          },
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ...List.generate(_carouselImages.length, (index) {
              final isActive = index == _currentCarouselIndex;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isActive ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isActive
                      ? colors.primary
                      : (colors.isLight
                            ? colors.primary.withValues(alpha: .25)
                            : Colors.white38),
                  borderRadius: BorderRadius.circular(999),
                ),
              );
            }),
            if (!_reduceMotion)
              IconButton(
                tooltip: _paused ? 'Play slides' : 'Pause slides',
                iconSize: 19,
                color: colors.description,
                icon: Icon(
                  _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                ),
                onPressed: () {
                  setState(() => _paused = !_paused);
                  _scheduleRotation();
                },
              )
            else
              const SizedBox(height: 32),
          ],
        ),
      ],
    );
  }

  Widget _buildCarouselArrow({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white, size: 30),
        tooltip: icon == Icons.chevron_left ? 'Previous slide' : 'Next slide',
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _scheduleRotation();
  }

  void _scheduleRotation() {
    _rotation?.cancel();
    if (_paused || _reduceMotion || !TickerMode.valuesOf(context).enabled) {
      return;
    }
    _rotation = Timer.periodic(const Duration(seconds: 8), (_) {
      if (!_carouselController.hasClients ||
          _carouselController.position.isScrollingNotifier.value ||
          _hasImage ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      _nextCarouselImage();
    });
  }

  void _previousCarouselImage() => _moveSlide(-1);
  void _nextCarouselImage() => _moveSlide(1);

  void _moveSlide(int delta) {
    final page = _carouselController.page!.round();
    final target = page == 0 && delta < 0
        ? _carouselImages.length - 1
        : page + delta;
    if (_reduceMotion) {
      _carouselController.jumpToPage(target);
    } else {
      _carouselController.animateToPage(
        target,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _rotation?.cancel();
    _carouselController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final connectivity = context.watch<ConnectivityProvider>();
    return LandingBackground.workspace(
      child: SingleChildScrollView(
        child: PageContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(context),

              if (connectivity.isOffline) ...[
                const SizedBox(height: 16),

                OfflineBanner(
                  message:
                      'Internet connection is required to classify '
                      'Guso images. You can still review the selected '
                      'image while offline.',
                  onRetry: () async {
                    final connectivityProvider = context
                        .read<ConnectivityProvider>();

                    await connectivityProvider.refreshConnection();

                    if (!mounted) return;

                    if (connectivityProvider.isOnline) {
                      setState(() {
                        _errorMessage = null;
                      });
                    }
                  },
                ),
              ],

              if (_errorMessage != null && !_saveFailed) ...[
                const SizedBox(height: 16),

                ErrorMessage(
                  message: _errorMessage!,
                  onDismiss: () {
                    setState(() {
                      _errorMessage = null;
                    });
                  },
                ),
              ],

              const SizedBox(height: 24),

              ImageUploadArea(
                image: _selectedImage,
                isSaving: _isSaving,
                onImageChanged: _handleImageChanged,
                isAnalyzing: _isAnalyzing,
              ),

              if (!_hasImage) ...[
                const SizedBox(height: 20),
                const SizedBox(width: double.infinity, child: _PhotoTips()),
              ],
              if (_hasResult) ...[
                const SizedBox(height: 24),

                ClassificationReport(result: _result!),
                const SizedBox(height: 24),
                ResultActions(
                  onUploadNext: _uploadNext,
                  onSave: _saveResult,
                  isSaved: _isSaved,
                  isSaving: _isSaving,
                  canSaveResult: _result!.canSave,
                  saveFailed: _saveFailed,
                  saveError: _saveFailed ? _errorMessage : null,
                ),
              ],

              if (_hasImage && !_hasResult) ...[
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed:
                        _hasImage &&
                            !_isAnalyzing &&
                            !_hasResult &&
                            connectivity.isOnline
                        ? _classifyImage
                        : null,
                    icon: Icon(
                      _isAnalyzing
                          ? Icons.hourglass_top_rounded
                          : Icons.auto_awesome_outlined,
                    ),
                    label: Text(
                      _isAnalyzing
                          ? 'Analyzing...'
                          : connectivity.isOffline
                          ? 'Offline'
                          : 'Classify',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoTips extends StatelessWidget {
  const _PhotoTips();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      alignment: WrapAlignment.spaceEvenly,
      spacing: 24,
      runSpacing: 12,
      children: [
        _Tip(Icons.wb_sunny_outlined, 'Use even lighting'),
        _Tip(Icons.center_focus_strong_outlined, 'Keep the guso in focus'),
        _Tip(Icons.layers_outlined, 'Use a plain background'),
      ],
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: colors.primary, size: 21),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              color: colors.description,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
