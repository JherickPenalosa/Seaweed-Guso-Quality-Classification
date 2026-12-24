import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../widgets/seaweed_guide/guide_theme.dart';
import '../../models/seaweed_info.dart';
import '../../widgets/guso_background.dart';
import '../../widgets/seaweed_guide/guide_language_selector.dart';
import '../../widgets/seaweed_guide/seaweed_card.dart';

class SeaweedDetailScreen extends StatefulWidget {
  final SeaweedInfo seaweed;
  final String language;
  const SeaweedDetailScreen({
    super.key,
    required this.seaweed,
    required this.language,
  });
  @override
  State<SeaweedDetailScreen> createState() => _SeaweedDetailScreenState();
}

class _SeaweedDetailScreenState extends State<SeaweedDetailScreen> {
  late String _language = widget.language;

  @override
  Widget build(BuildContext context) => GuideTheme(builder: _page);

  Widget _page(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final entry = widget.seaweed;
    return Scaffold(
      appBar: AppBar(
        title: Text('Seaweed Guide'),
        backgroundColor: colors.inset,
      ),
      body: GusoBackground(
        light: colors.isLight,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            GuideLanguageSelector(
              language: _language,
              onChanged: (value) => setState(() => _language = value),
            ),
            const SizedBox(height: 12),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.large),
                boxShadow: colors.panelShadow,
              ),
              child: GuidePhoto(seaweed: entry, aspectRatio: 4 / 3),
            ),
            const SizedBox(height: 18),
            Text(
              entry.getName(_language),
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: colors.heading,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              entry.scientificName,
              style: TextStyle(
                fontStyle: FontStyle.italic,
                color: colors.primary,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              entry.getDescription(_language),
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: colors.description,
              ),
            ),
            _section(
              colors,
              Icons.visibility_outlined,
              'Identification',
              entry.getIdentification(_language),
            ),
            _section(
              colors,
              Icons.public_rounded,
              'Habitat',
              entry.getHabitat(_language),
            ),
            _section(
              colors,
              Icons.eco_outlined,
              'Common uses',
              entry.getUses(_language),
            ),
            _section(
              colors,
              Icons.translate_rounded,
              'Names',
              'English  ·  ${entry.englishName}\nFilipino  ·  ${entry.filipinoName}\nBisaya  ·  ${entry.bisayaName}',
            ),
            const SizedBox(height: 16),
            Text(
              'Local names may vary by region and community.',
              style: TextStyle(color: colors.description, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(
    ColorScheme colors,
    IconData icon,
    String title,
    String text,
  ) => Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: colors.surface,
      boxShadow: colors.panelShadow,
      borderRadius: BorderRadius.circular(AppRadius.large),
      border: Border.all(color: colors.panelBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: colors.primary, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: colors.heading,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          text,
          style: TextStyle(
            color: colors.description,
            height: 1.5,
            fontSize: 15,
          ),
        ),
      ],
    ),
  );
}
