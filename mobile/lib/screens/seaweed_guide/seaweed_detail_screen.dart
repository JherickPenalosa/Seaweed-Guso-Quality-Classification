import 'package:flutter/material.dart';

import '../../app/theme.dart';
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
  Widget build(BuildContext context) {
    final entry = widget.seaweed;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seaweed Guide'),
        backgroundColor: AppColors.surfaceDark,
      ),
      body: GusoBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            GuideLanguageSelector(
              language: _language,
              onChanged: (value) => setState(() => _language = value),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.large),
              child: GuidePhoto(seaweed: entry, aspectRatio: 4 / 3),
            ),
            const SizedBox(height: 18),
            Text(
              entry.getName(_language),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              entry.scientificName,
              style: const TextStyle(
                fontStyle: FontStyle.italic,
                color: AppColors.primary,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              entry.getDescription(_language),
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            _section(
              Icons.visibility_outlined,
              'Identification',
              entry.getIdentification(_language),
            ),
            _section(
              Icons.public_rounded,
              'Habitat',
              entry.getHabitat(_language),
            ),
            _section(
              Icons.eco_outlined,
              'Common uses',
              entry.getUses(_language),
            ),
            _section(
              Icons.translate_rounded,
              'Names',
              'English  ·  ${entry.englishName}\nFilipino  ·  ${entry.filipinoName}\nBisaya  ·  ${entry.bisayaName}',
            ),
            const SizedBox(height: 16),
            const Text(
              'Local names may vary by region and community.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(IconData icon, String title, String text) => Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.large),
      border: Border.all(color: AppColors.borderLight),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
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
          style: const TextStyle(
            color: AppColors.textSecondary,
            height: 1.5,
            fontSize: 15,
          ),
        ),
      ],
    ),
  );
}
