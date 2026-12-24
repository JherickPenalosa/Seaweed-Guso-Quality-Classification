import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../widgets/seaweed_guide/guide_theme.dart';
import '../../data/seaweed_data.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/guso_background.dart';
import '../../widgets/seaweed_guide/guide_language_selector.dart';
import '../../widgets/seaweed_guide/seaweed_card.dart';
import 'seaweed_detail_screen.dart';

class SeaweedGuideScreen extends StatefulWidget {
  const SeaweedGuideScreen({super.key});
  @override
  State<SeaweedGuideScreen> createState() => _SeaweedGuideScreenState();
}

class _SeaweedGuideScreenState extends State<SeaweedGuideScreen> {
  final _search = TextEditingController();
  String _language = 'English';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    setState(_search.clear);
  }

  @override
  Widget build(BuildContext context) => GuideTheme(builder: _page);

  Widget _page(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final items = SeaweedData.seaweeds
        .where((entry) => entry.matchesSearch(_search.text, _language))
        .toList();
    return Scaffold(
      body: GusoBackground(
        light: colors.isLight,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Row(
              children: [
                Icon(Icons.menu_book_rounded, color: colors.primary, size: 28),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Seaweed Guide',
                    style: TextStyle(
                      color: colors.heading,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                      letterSpacing: -.6,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Explore seaweeds by name, appearance, habitat, and common uses.',
              style: TextStyle(
                fontSize: 15,
                height: 1.45,
                color: colors.description,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: 'Search by name',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: _clear,
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            GuideLanguageSelector(
              language: _language,
              onChanged: (value) {
                FocusScope.of(context).unfocus();
                setState(() => _language = value);
              },
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matches',
                message: 'Try a scientific name or a name in $_language.',
                actionLabel: 'Clear search',
                actionIcon: Icons.clear,
                onAction: _clear,
              )
            else ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  items.length == 1 ? '1 entry' : '${items.length} entries',
                  style: TextStyle(
                    color: colors.description,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final entry in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: SeaweedCard(
                    key: ValueKey(entry.id),
                    seaweed: entry,
                    language: _language,
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SeaweedDetailScreen(
                            seaweed: entry,
                            language: _language,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
