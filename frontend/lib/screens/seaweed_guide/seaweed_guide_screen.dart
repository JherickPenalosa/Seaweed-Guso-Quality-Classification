import '../../app/web_paths.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../data/seaweed_data.dart';
import '../../models/seaweed_info.dart';
import '../../providers/seaweed_language_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/seaweed_guide/seaweed_card.dart';
import '../../widgets/seaweed_guide/guide_page.dart';
import 'seaweed_detail_screen.dart';

class SeaweedGuideScreen extends StatefulWidget {
  const SeaweedGuideScreen({super.key, this.navigation, this.initialPath});
  final String? initialPath;
  final GuideNavigation? navigation;

  @override
  State<SeaweedGuideScreen> createState() => _SeaweedGuideScreenState();
}

class _SeaweedGuideScreenState extends State<SeaweedGuideScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final item = WebPaths.itemAt(widget.initialPath);
    if (item != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ModalRoute.isCurrentOf(context) == true) {
          _openSeaweedDetails(context, item);
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SeaweedInfo> _filteredSeaweeds(SeaweedLanguage language) {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return SeaweedData.seaweeds;
    }

    return SeaweedData.seaweeds.where((seaweed) {
      final scientificName = seaweed.scientificName.toLowerCase();

      final localizedName = seaweed.getName(language).toLowerCase();

      final englishName = seaweed.englishName.toLowerCase();

      final filipinoName = seaweed.filipinoName.toLowerCase();

      final bisayaName = seaweed.bisayaName.toLowerCase();

      return scientificName.contains(query) ||
          localizedName.contains(query) ||
          englishName.contains(query) ||
          filipinoName.contains(query) ||
          bisayaName.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final languageProvider = context.watch<SeaweedLanguageProvider>();

    final language = languageProvider.language;

    final seaweeds = _filteredSeaweeds(language);

    return GuidePage(
      navigation: widget.navigation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.navigation != null) ...[
            const GuideBackButton(toLanding: true),
            const SizedBox(height: 24),
          ],
          const GuideHeader(),
          _buildControls(context, language),
          const SizedBox(height: 24),
          if (seaweeds.isEmpty)
            _buildEmptySearch()
          else ...[
            Text(
              '${seaweeds.length} ${seaweeds.length == 1 ? "entry" : "entries"}',
              semanticsLabel: '${seaweeds.length} guide results',
              style: TextStyle(
                color: colors.description,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            _buildGrid(seaweeds),
          ],
        ],
      ),
    );
  }

  Widget _buildControls(
    BuildContext context,
    SeaweedLanguage selectedLanguage,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 700;

        final colors = Theme.of(context).colorScheme;
        final search = TextField(
          controller: _searchController,
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          decoration: InputDecoration(
            filled: colors.isLight ? true : null,
            fillColor: colors.isLight ? colors.surface : null,
            enabledBorder: colors.isLight
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    borderSide: BorderSide(color: colors.outlineVariant),
                  )
                : null,
            focusedBorder: colors.isLight
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    borderSide: BorderSide(color: colors.primary, width: 2),
                  )
                : null,
            hintText: isCompact
                ? 'Search by name'
                : 'Search by scientific or local name...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchQuery.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();

                      setState(() {
                        _searchQuery = '';
                      });
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        );

        final languageSelector = GuideLanguageSelector(
          selectedLanguage: selectedLanguage,
        );

        if (isCompact) {
          return Column(
            children: [
              search,

              const SizedBox(height: 14),

              Align(alignment: Alignment.centerLeft, child: languageSelector),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: search),

            const SizedBox(width: 18),

            languageSelector,
          ],
        );
      },
    );
  }

  Widget _buildGrid(List<SeaweedInfo> seaweeds) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final columns = ((width + 20) / 316).floor().clamp(1, 4);
        return Column(
          spacing: 20,
          children: [
            for (var start = 0; start < seaweeds.length; start += columns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [
                    for (var i = start; i < start + columns; i++)
                      Expanded(
                        child: i >= seaweeds.length
                            ? const SizedBox.shrink()
                            : SeaweedCard(
                                seaweed: seaweeds[i],
                                onTap: () =>
                                    _openSeaweedDetails(context, seaweeds[i]),
                              ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildEmptySearch() {
    return EmptyState(
      icon: Icons.search_off_rounded,
      title: 'No Seaweed Found',
      message:
          'Try searching using another scientific, common, '
          'Filipino, or Bisaya name.',
      actionLabel: 'Clear Search',
      onAction: () {
        _searchController.clear();

        setState(() {
          _searchQuery = '';
        });
      },
    );
  }

  void _openSeaweedDetails(BuildContext context, SeaweedInfo seaweed) {
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: RouteSettings(name: WebPaths.detail(seaweed)),
        builder: (_) => SeaweedDetailScreen(
          seaweed: seaweed,
          navigation: widget.navigation,
        ),
      ),
    );
  }
}
