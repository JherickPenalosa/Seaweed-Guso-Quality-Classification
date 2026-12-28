import '../../widgets/common/busy_indicator.dart';

import 'package:mobile/widgets/loading_skeleton.dart';

import 'dart:async';
import 'dart:io';

import 'package:provider/provider.dart';

import '../../models/classification_record.dart';
import '../../providers/classification_provider.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/theme.dart';
import '../../widgets/guso_background.dart';
import '../../models/classification_result.dart';
import '../../services/mobile_auth_service.dart';
import '../../services/mobile_classification_api_service.dart';
import '../../widgets/classification_report.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';

extension _PhotoPalette on ColorScheme {
  bool get light => brightness == Brightness.light;
  Color get ink => light ? onSurface : Colors.white;
  Color get muted => light ? onSurfaceVariant : AppColors.textSecondary;
  Color get panel => light ? surface : AppColors.surfaceDark;
  Color get edge => light ? outlineVariant : AppColors.borderLight;
  List<BoxShadow>? get depth => light
      ? const [
          BoxShadow(
            color: Color(0x15124D30),
            blurRadius: 22,
            offset: Offset(0, 7),
          ),
        ]
      : null;
}

final _classifyLight = AppTheme.lightTheme.copyWith(
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
    ),
  ),
);

class ClassificationScreen extends StatefulWidget {
  const ClassificationScreen({
    super.key,
    this.imagePicker,
    this.api = const MobileClassificationApiService(),
  });
  final ImagePicker? imagePicker;
  final MobileClassificationApiService api;

  @override
  State<ClassificationScreen> createState() => ClassificationScreenState();
}

class ClassificationScreenState extends State<ClassificationScreen> {
  late final ImagePicker _imagePicker = widget.imagePicker ?? ImagePicker();

  XFile? _selectedImage;
  ClassificationResult? _result;
  ImageSource? _pickingSource;
  bool get _isPickingImage => _pickingSource != null;
  bool _isClassifying = false;
  bool _isSaving = false;
  bool _isSaved = false;
  int? _lastDiscardVersion;
  String? _classificationError;
  String? _rejection;
  String? _saveError;
  final _analysisErrorKey = GlobalKey();
  final _warningKey = GlobalKey();
  final _saveFeedbackKey = GlobalKey();

  Timer? _rotation;

  void _scheduleSlide() {
    _rotation?.cancel();
    if (!TickerMode.valuesOf(context).enabled ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _rotation = Timer.periodic(const Duration(seconds: 8), (_) {
      if (!mounted ||
          _selectedImage != null ||
          _isPickingImage ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
          ModalRoute.of(context)?.isCurrent != true ||
          !_carouselController.hasClients ||
          _carouselController.position.isScrollingNotifier.value) {
        return;
      }
      _carouselController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  final PageController _carouselController = PageController();

  int _currentCarouselIndex = 0;

  final List<String> _carouselImages = const [
    'assets/images/carousel/carousel_1.jpg',
    'assets/images/carousel/carousel_2.jpg',
    'assets/images/carousel/carousel_3.jpg',
    'assets/images/carousel/carousel_4.jpg',
    'assets/images/carousel/carousel_5.jpg',
    'assets/images/carousel/carousel_6.jpg',
    'assets/images/carousel/carousel_7.jpg',
  ];

  final _previewKey = GlobalKey();
  Future<bool> takePhoto() => _pickImage(ImageSource.camera);

  Future<bool> _pickImage(ImageSource source) async {
    if (_isPickingImage || _isClassifying || _isSaving) {
      return false;
    }
    setState(() {
      _pickingSource = source;
    });
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 90,
      );
      if (!mounted) return false;
      if (image != null) {
        setState(() {
          _selectedImage = image;
          _result = null;
          _classificationError = null;
          _rejection = null;
          _saveError = null;
          _isSaved = false;
        });
        context.read<ClassificationProvider>().setUnsavedResult(false);
        if (source == ImageSource.camera) _reveal(_previewKey);
        return true;
      }
    } catch (_) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? 'Could not open the camera. Check camera access or choose a gallery photo.'
                : 'Could not open the gallery. Check photo access and try again.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _pickingSource = null;
        });
      }
    }
    return false;
  }

  Future<void> _classifyImage() async {
    final image = _selectedImage;
    if (image == null || _isClassifying || _isSaving) return;

    setState(() {
      _isClassifying = true;
      _classificationError = null;
      _rejection = null;
      _saveError = null;
      _result = null;
      _isSaved = false;
    });

    try {
      final response = await widget.api.classifyImage(image: image);

      final rawResult = response['result'];

      if (rawResult is! Map) {
        throw const MobileAuthException(
          'The assessment could not be read. Try again.',
        );
      }

      final resultData = Map<String, dynamic>.from(rawResult);

      final status = resultData['eligibility_status'];
      if ((status != null && status != 'eligible') ||
          (status == null &&
              resultData.containsKey('quality_grade') &&
              resultData['quality_grade'] == null &&
              resultData['classification_id'] == null)) {
        if (!mounted) return;
        setState(() {
          _rejection = switch (status) {
            'not_seaweed' => 'No seaweed detected',
            'other_seaweed' => 'Unsupported seaweed',
            _ => 'Image not verified',
          };
        });
        context.read<ClassificationProvider>().setUnsavedResult(false);
        _reveal(_warningKey);
        return;
      }

      final result = ClassificationResult.fromJson({
        ...resultData,
        'summary': resultData['message'] ?? 'Classification successful.',
      });

      if (!mounted) return;

      if (!result.hasQualityGrade || (result.classificationId ?? 0) <= 0) {
        throw const MobileAuthException(
          'The result was incomplete. Please try classifying again.',
        );
      }
      setState(() {
        _result = result;
      });

      context.read<ClassificationProvider>().setUnsavedResult(true);
    } on MobileAuthException catch (error) {
      if (!mounted) return;

      setState(() {
        _classificationError = error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _classificationError =
            'An unexpected error occurred. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isClassifying = false;
        });
        if (_classificationError != null) _reveal(_analysisErrorKey);
      }
    }
  }

  Future<void> _saveResult() async {
    final result = _result;
    final image = _selectedImage;

    if (result == null ||
        !result.hasQualityGrade ||
        image == null ||
        _isPickingImage ||
        _isSaving ||
        _isSaved) {
      return;
    }

    final classificationId = result.classificationId;

    if (classificationId == null || classificationId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This assessment has no record ID and cannot be saved.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _saveError = null;
      _isSaving = true;
    });

    try {
      await widget.api.saveClassification(classificationId: classificationId);

      if (!mounted) return;

      final record = ClassificationRecord(
        id: classificationId,
        imagePath: image.path,
        result: result,
        createdAt: DateTime.now(),
      );

      context.read<ClassificationProvider>().addRecord(record);
      context.read<ClassificationProvider>().setUnsavedResult(false);

      setState(() {
        _isSaved = true;
      });
    } on MobileAuthException catch (error) {
      if (!mounted) return;
      setState(() => _saveError = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _saveError = 'Please check your connection and try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
        _reveal(_saveFeedbackKey);
      }
    }
  }

  void _uploadNext() {
    if (_isClassifying || _isSaving) return;
    setState(() {
      _selectedImage = null;
      _result = null;
      _classificationError = null;
      _rejection = null;
      _saveError = null;
      _isSaved = false;
    });
    context.read<ClassificationProvider>().setUnsavedResult(false);
  }

  void _reveal(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = key.currentContext;
      if (target == null || !TickerMode.valuesOf(target).enabled) return;
      Scrollable.ensureVisible(
        target,
        alignment: .45,
        duration: MediaQuery.disableAnimationsOf(target)
            ? Duration.zero
            : const Duration(milliseconds: 250),
      );
    });
  }

  @override
  void dispose() {
    _rotation?.cancel();
    _carouselController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scheduleSlide();
    final provider = context.watch<ClassificationProvider>();
    final currentDiscardVersion = provider.discardVersion;
    if (_lastDiscardVersion == null) {
      _lastDiscardVersion = currentDiscardVersion;
      return;
    }
    if (currentDiscardVersion != _lastDiscardVersion) {
      _lastDiscardVersion = currentDiscardVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _selectedImage = null;
          _result = null;
          _classificationError = null;
          _rejection = null;
          _saveError = null;
          _isSaved = false;
          _isClassifying = false;
          _isSaving = false;
          _pickingSource = null;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final light = context.select<SettingsProvider, bool>((s) => s.lightMode);
    return Theme(
      data: light ? _classifyLight : Theme.of(context),
      child: Builder(builder: _page),
    );
  }

  Widget _page(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colors.light
          ? AppTheme.mintBackground.first
          : AppColors.background,
      body: GusoBackground(
        light: colors.light,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              _buildCarouselSection(context),
              const SizedBox(height: 20),
              if (_selectedImage == null)
                _buildUploadCard(context)
              else
                KeyedSubtree(
                  key: _previewKey,
                  child: _buildSelectedImageCard(context),
                ),
              if (_result != null) ...[
                const SizedBox(height: 16),
                ClassificationReport(result: _result!),
                const SizedBox(height: 16),
                _resultActions(),
                if (_saveError != null || _isSaved) ...[
                  const SizedBox(height: 12),
                  _feedback(
                    context,
                    key: _saveFeedbackKey,
                    color: _isSaved
                        ? colors.primary
                        : colors.light
                        ? colors.error
                        : const Color(0xFFFFB4AB),
                    icon: _isSaved
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    title: _isSaved
                        ? 'Saved to History'
                        : 'Could not save result',
                    message: _saveError,
                  ),
                ],
              ],
              if (_selectedImage == null) ...[
                const SizedBox(height: 16),
                _buildInstructionCard(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final firstName = context.watch<AuthProvider>().firstName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          firstName.isEmpty ? 'Welcome back' : 'Welcome back, $firstName',
          style: TextStyle(
            color: colors.primary,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.image_search_rounded, color: colors.primary, size: 28),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Classify guso quality',
                style: TextStyle(
                  color: colors.ink,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.6,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Take or upload a clear photo of your guso to check its quality.',
          style: TextStyle(color: colors.muted, fontSize: 15, height: 1.4),
        ),
      ],
    );
  }

  // Carousel Feature Section

  Widget _buildCarouselSection(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.large),
            boxShadow: colors.depth,
          ),
          child: AspectRatio(
            aspectRatio: 1600 / 700,
            child: PageView.builder(
              controller: _carouselController,

              onPageChanged: (index) {
                setState(() {
                  _currentCarouselIndex = index % _carouselImages.length;
                });
              },
              itemBuilder: (context, index) {
                return Image.asset(
                  _carouselImages[index % _carouselImages.length],
                  frameBuilder: photoFrame,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: colors.panel,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.image_not_supported_outlined,
                              color: (colors.light
                                  ? colors.onSurfaceVariant
                                  : AppColors.textMuted),
                              size: 34,
                            ),
                            SizedBox(height: AppSpacing.sm),
                            Text(
                              'Carousel image unavailable',
                              style: TextStyle(
                                color: (colors.light
                                    ? colors.onSurfaceVariant
                                    : AppColors.textMuted),
                              ),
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

        const SizedBox(height: AppSpacing.sm),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_carouselImages.length, (index) {
            final isActive = index == _currentCarouselIndex;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isActive ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: isActive
                    ? colors.primary
                    : (colors.light
                          ? const Color(0xFF92B49A)
                          : AppColors.borderLight),
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _pickerIcon(BuildContext context, ImageSource source, IconData icon) {
    final colors = Theme.of(context).colorScheme;
    if (_pickingSource != source) return Icon(icon, size: 20);
    return SizedBox.square(
      dimension: 20,
      child: BusyIndicator(
        strokeWidth: 2,
        color: colors.primary,
        semanticsLabel: source == ImageSource.camera
            ? 'Opening camera'
            : 'Opening gallery',
      ),
    );
  }

  Widget _buildUploadCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.medium),
    );
    const size = Size(0, 52);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.panel,
        boxShadow: colors.depth,
        borderRadius: BorderRadius.circular(AppRadius.extraLarge),
        border: Border.all(
          color: colors.light
              ? colors.outlineVariant
              : colors.primary.withValues(alpha: .38),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: CircleAvatar(
              radius: 24,
              backgroundColor: (colors.light
                  ? colors.primaryContainer
                  : AppColors.primaryDark),
              child: Icon(
                Icons.add_photo_alternate_outlined,
                color: colors.primary,
                size: 26,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Upload a guso photo',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.ink,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'PNG, JPG or JPEG',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.muted),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              minimumSize: size,
              shape: shape,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            ),
            onPressed: _isPickingImage ? null : takePhoto,
            icon: _pickerIcon(
              context,
              ImageSource.camera,
              Icons.photo_camera_outlined,
            ),
            label: const Text('Take photo'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: size,
              shape: shape,
              foregroundColor: colors.ink,
              side: BorderSide(
                color: (colors.light
                    ? colors.onSurfaceVariant
                    : AppColors.textMuted),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            ),
            onPressed: _isPickingImage
                ? null
                : () => _pickImage(ImageSource.gallery),
            icon: _pickerIcon(
              context,
              ImageSource.gallery,
              Icons.photo_library_outlined,
            ),
            label: const Text(
              'Choose from gallery',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedImageCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final busy = _isPickingImage || _isClassifying || _isSaving;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.medium),
    );
    final secondary = OutlinedButton.styleFrom(
      shape: shape,
      minimumSize: const Size(0, 52),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      foregroundColor: colors.ink,
      side: BorderSide(
        color: colors.light ? colors.outline : AppColors.borderLight,
      ),
    );
    final change = OutlinedButton.icon(
      style: secondary,
      onPressed: busy ? null : () => _pickImage(ImageSource.gallery),
      icon: _pickerIcon(context, ImageSource.gallery, Icons.swap_horiz_rounded),
      label: const Text('Change'),
    );
    final remove = OutlinedButton.icon(
      style: secondary.copyWith(
        foregroundColor: busy
            ? null
            : WidgetStatePropertyAll(
                colors.light ? colors.error : const Color(0xFFFFA49A),
              ),
      ),
      onPressed: busy ? null : _uploadNext,
      icon: Icon(Icons.delete_outline, size: 20),
      label: const Text('Remove'),
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.panel,
        boxShadow: colors.depth,
        borderRadius: BorderRadius.circular(AppRadius.extraLarge),
        border: Border.all(
          color: colors.light
              ? colors.outlineVariant
              : colors.primary.withValues(alpha: .38),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.medium),
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: colors.light
                        ? const Color(0xFFF1F7F2)
                        : Colors.black38,
                    child: Image.file(
                      File(_selectedImage!.path),
                      frameBuilder: photoFrame,
                      fit: BoxFit.contain,
                      semanticLabel: 'Selected photo',
                      errorBuilder: (_, _, _) =>
                          Center(child: Text('Unable to display image')),
                    ),
                  ),
                  if (_isClassifying)
                    Semantics(
                      liveRegion: true,
                      child: const ColoredBox(
                        color: Color(0xAA000000),
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                BusyIndicator(
                                  semanticsLabel: 'Analyzing photo',
                                  strokeWidth: 3,
                                  color: AppColors.primary,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Analyzing your photo...',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 17,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_rejection != null) ...[
            KeyedSubtree(
              key: _warningKey,
              child: _feedback(
                context,
                color: colors.light
                    ? const Color(0xFF805300)
                    : AppColors.warning,
                icon: Icons.warning_amber_rounded,
                title: _rejection!,
                message: 'No grade was assigned, so this photo cannot be saved to History. Try a clear, well-lit close-up of guso.',
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                shape: shape,
                minimumSize: const Size(0, 52),
              ),
              onPressed: busy ? null : _uploadNext,
              icon: Icon(Icons.add_photo_alternate_outlined),
              label: const Text(
                'Choose another photo',
                textAlign: TextAlign.center,
              ),
            ),
          ] else ...[
            if (!_isClassifying &&
                _result == null &&
                _classificationError == null) ...[
              Row(
                children: [
                  Icon(Icons.image_outlined, color: colors.primary, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ready for classification',
                      style: TextStyle(
                        color: colors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            LayoutBuilder(
              builder: (context, bounds) {
                if (bounds.maxWidth < 232 ||
                    MediaQuery.textScalerOf(context).scale(16) > 18) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [change, const SizedBox(height: 8), remove],
                  );
                }
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: change),
                      const SizedBox(width: 8),
                      Expanded(child: remove),
                    ],
                  ),
                );
              },
            ),
            if (_classificationError != null) ...[
              const SizedBox(height: 12),
              _feedback(
                context,
                key: _analysisErrorKey,
                color: colors.light ? colors.error : const Color(0xFFFFB4AB),
                icon: Icons.error_outline,
                title: 'Could not classify photo',
                message: _classificationError,
              ),
            ],
            if (_result == null) ...[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  shape: shape,
                  minimumSize: const Size(0, 52),
                ),
                onPressed: busy ? null : _classifyImage,
                icon: Icon(Icons.auto_awesome_outlined, size: 20),
                label: Text(
                  _isClassifying
                      ? 'Analyzing...'
                      : _classificationError != null
                      ? 'Retry classification'
                      : 'Classify guso',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _feedback(
    BuildContext context, {
    Key? key,
    required Color color,
    required IconData icon,
    required String title,
    String? message,
  }) {
    return Semantics(
      key: key,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(AppRadius.medium),
          border: Border.all(color: color.withValues(alpha: .5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      message,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.ink,
                        height: 1.45,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultActions() {
    final busy = _isSaving || _isPickingImage;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.medium),
    );
    const size = Size(0, 52);
    const padding = EdgeInsets.symmetric(horizontal: 8, vertical: 12);
    final next = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: size,
        shape: shape,
        padding: padding,
      ),
      onPressed: busy ? null : _uploadNext,
      icon: Icon(Icons.add_photo_alternate_outlined, size: 18),
      label: const Text('Upload next', textAlign: TextAlign.center),
    );
    final save = ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        minimumSize: size,
        shape: shape,
        padding: padding,
      ),
      onPressed: busy || _isSaved ? null : _saveResult,
      icon: _isSaving
          ? const SizedBox.square(
              dimension: 18,
              child: BusyIndicator(semanticsLabel: 'Saving to History'),
            )
          : Icon(
              _isSaved ? Icons.check_outlined : Icons.bookmark_add_outlined,
              size: 18,
            ),
      label: Text(
        _isSaving
            ? 'Saving...'
            : _isSaved
            ? 'Saved'
            : _saveError != null
            ? 'Retry save'
            : 'Save result',
        textAlign: TextAlign.center,
      ),
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        if (bounds.maxWidth < 304 ||
            MediaQuery.textScalerOf(context).scale(16) > 18) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [save, const SizedBox(height: 10), next],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: next),
              const SizedBox(width: 10),
              Expanded(child: save),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInstructionCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.panel,
        boxShadow: colors.depth,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: colors.edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, color: colors.primary, size: 21),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'For better results',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _buildTip(context, 'Fill the frame with guso.'),
          const SizedBox(height: AppSpacing.sm),
          _buildTip(context, 'Use even light and avoid shadows.'),
          const SizedBox(height: AppSpacing.sm),
          _buildTip(
            context,
            'Keep the camera steady and the background simple.',
          ),
        ],
      ),
    );
  }

  Widget _buildTip(BuildContext context, String text) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 5),
          child: Icon(Icons.circle, color: colors.primary, size: 6),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.muted, height: 1.5),
          ),
        ),
      ],
    );
  }
}
