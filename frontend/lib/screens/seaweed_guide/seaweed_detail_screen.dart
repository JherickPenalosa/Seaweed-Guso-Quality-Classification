import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../widgets/seaweed_guide/guide_page.dart';
import '../../models/seaweed_info.dart';
import '../../providers/seaweed_language_provider.dart';

class SeaweedDetailScreen extends StatelessWidget {
  final SeaweedInfo seaweed;
  final GuideNavigation? navigation;
  final bool fromLanding;

  const SeaweedDetailScreen({
    super.key,
    this.navigation,
    this.fromLanding = false,
    required this.seaweed,
  });

  @override
  Widget build(BuildContext context) {
    final language = context.watch<SeaweedLanguageProvider>().language;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: GuidePage(
          navigation: navigation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (navigation == null) const GuideHeader(),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 14,
                children: [
                  GuideBackButton(toLanding: fromLanding),
                  GuideLanguageSelector(selectedLanguage: language),
                ],
              ),
              const SizedBox(height: 28),
              _buildHeroSection(context, language),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, bounds) {
                  final sections = [
                    _buildInfoSection(
                      title: 'Identification',
                      icon: Icons.visibility_outlined,
                      content: seaweed.getIdentification(language),
                    ),
                    _buildInfoSection(
                      title: 'Habitat',
                      icon: Icons.public_outlined,
                      content: seaweed.getHabitat(language),
                    ),
                    _buildInfoSection(
                      title: 'Common Uses',
                      icon: Icons.eco_outlined,
                      content: seaweed.getUses(language),
                    ),
                  ];
                  if (bounds.maxWidth < 1000) {
                    return Column(spacing: 16, children: sections);
                  }
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 18,
                      children: [
                        for (final section in sections)
                          Expanded(child: section),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              _buildLocalNameNote(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context, SeaweedLanguage language) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 750;

        Widget buildImage(double height) {
          return Container(
            width: double.infinity,
            height: height,
            decoration: BoxDecoration(
              color: AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(AppRadius.large),
              border: Border.all(color: AppColors.disabled, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.large - 2),
              child: Image.asset(
                seaweed.imagePath,
                semanticLabel: seaweed.getName(language),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.image_not_supported_outlined,
                          size: 54,
                          color: AppColors.textMuted,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Image not available',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        }

        Widget buildInformation() {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.large),
              border: Border.all(color: AppColors.disabled, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  seaweed.getName(language),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  seaweed.scientificName,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 18),

                Text(
                  seaweed.getDescription(language),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        }

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildImage(280),

              const SizedBox(height: 18),

              buildInformation(),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(flex: 5, child: buildImage(360)),

            const SizedBox(width: 24),

            Expanded(flex: 4, child: buildInformation()),
          ],
        );
      },
    );
  }

  Widget _buildInfoSection({
    required String title,
    required IconData icon,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: AppColors.disabled),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: Icon(icon, color: AppColors.primary, size: 23),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  content,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocalNameNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: AppColors.disabled),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: AppColors.primary, size: 20),

          SizedBox(width: 12),

          Expanded(
            child: Text(
              'Local seaweed names may vary depending on region and community usage.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
