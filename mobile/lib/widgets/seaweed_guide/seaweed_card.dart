import 'package:mobile/widgets/loading_skeleton.dart';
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
    final colors = Theme.of(context).colorScheme;
    return Material(
      elevation: colors.isLight ? 4 : 0,
      shadowColor: colors.isLight ? const Color(0x40124D30) : null,
      surfaceTintColor: colors.isLight ? Colors.transparent : null,
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
        side: BorderSide(color: colors.panelBorder),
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
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: colors.heading,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    seaweed.scientificName,
                    style: TextStyle(
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    seaweed.getDescription(language),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.description,
                      height: 1.45,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'View details',
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: colors.primary,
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
      frameBuilder: photoFrame,
      fit: BoxFit.cover,
      semanticLabel: seaweed.scientificName,
      errorBuilder: (_, _, _) => ColoredBox(
        color: Theme.of(context).colorScheme.inset,
        child: Center(child: Text('Image unavailable')),
      ),
    ),
  );
}
