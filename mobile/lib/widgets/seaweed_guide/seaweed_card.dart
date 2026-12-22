import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../models/seaweed_info.dart';

class SeaweedCard extends StatelessWidget {
  final SeaweedInfo seaweed;
  final String language;
  final VoidCallback onTap;

  const SeaweedCard({
    super.key,
    required this.seaweed,
    required this.language,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GuidePhoto(seaweed: seaweed),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    seaweed.getName(language),
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    seaweed.scientificName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    seaweed.getDescription(language),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.45,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    children: [
                      Flexible(
                        child: Text(
                          'View details',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GuidePhoto extends StatelessWidget {
  const GuidePhoto({
    super.key,
    required this.seaweed,
    this.aspectRatio = 16 / 9,
  });
  final SeaweedInfo seaweed;
  final double aspectRatio;
  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: aspectRatio,
    child: Image.asset(
      seaweed.imagePath,
      fit: BoxFit.cover,
      semanticLabel: seaweed.scientificName,
      errorBuilder: (_, _, _) => const ColoredBox(
        color: AppColors.surfaceDark,
        child: Center(child: Text('Image unavailable')),
      ),
    ),
  );
}
