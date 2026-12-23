import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../models/seaweed_info.dart';
import '../../providers/seaweed_language_provider.dart';

class SeaweedCard extends StatelessWidget {
  final SeaweedInfo seaweed;
  final VoidCallback onTap;

  const SeaweedCard({super.key, required this.seaweed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final language = context.watch<SeaweedLanguageProvider>().language;

    final name = seaweed.getName(language);
    return Material(
      color: colors.surface,
      elevation: colors.isLight ? 4 : 0,
      shadowColor: colors.isLight ? const Color(0x40124D30) : null,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
        side: BorderSide(color: colors.separator),
      ),
      child: InkWell(
        onTap: onTap,
        hoverColor: colors.primary.withValues(alpha: 0.07),
        focusColor: colors.primary.withValues(alpha: 0.15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.asset(
                seaweed.imagePath,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => Center(
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: colors.description,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      color: colors.heading,
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    seaweed.scientificName,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    seaweed
                        .getDescription(language)
                        .split('. ')
                        .first
                        .replaceFirst(RegExp(r'\.?$'), '.'),
                    style: TextStyle(
                      color: colors.description,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            const SizedBox(height: 20),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      'View details',
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: colors.primary,
                    size: 18,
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
