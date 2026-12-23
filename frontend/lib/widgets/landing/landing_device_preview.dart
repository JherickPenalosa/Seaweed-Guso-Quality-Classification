import 'package:flutter/material.dart';

import '../../app/theme.dart';

const _metal = LinearGradient(
  colors: [
    Color(0xFF75807E),
    Color(0xFFE1E6E4),
    Color(0xFF697371),
    Color(0xFFB4BFBC),
    Color(0xFF515C59),
  ],
);
const _shadow = BoxShadow(
  color: Colors.black54,
  blurRadius: 30,
  offset: Offset(0, 20),
);

BoxShadow _deviceShadow(BuildContext context) =>
    Theme.of(context).colorScheme.isLight
        ? const BoxShadow(
            color: Color(0x40123524),
            blurRadius: 26,
            offset: Offset(0, 14),
          )
        : _shadow;

/// Static, anonymous examples based on the current web and mobile interfaces.
class LandingDevicePreview extends StatelessWidget {
  const LandingDevicePreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Sample gUSo screens. Review a quality assessment on a laptop or upload a seaweed photo on a phone.',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.contain,
        child: DefaultTextStyle(
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            height: 1.2,
            fontWeight: FontWeight.w600,
          ),
          child: MediaQuery.withNoTextScaling(
            child: SizedBox(
              width: 840,
              height: 540,
              child: Stack(
                children: [
                  Positioned(
                    left: 40,
                    top: 48,
                    width: 726,
                    height: 420,
                    child: _Frame(radius: 20, inset: 14, child: _WebResult()),
                  ),
                  Positioned(
                    left: 4,
                    top: 464,
                    width: 798,
                    height: 21,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: _metal,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(3),
                          bottom: Radius.circular(18),
                        ),
                        boxShadow: [_deviceShadow(context)],
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          width: 120,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.black38,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 400,
                    top: 53,
                    child: CircleAvatar(
                      radius: 3,
                      backgroundColor: Color(0xFF354344),
                    ),
                  ),
                  Positioned(
                    right: 14,
                    bottom: 18,
                    width: 208,
                    height: 442,
                    child: _Frame(radius: 35, inset: 8, child: _MobileUpload()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({
    required this.radius,
    required this.inset,
    required this.child,
  });
  final double radius, inset;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        gradient: _metal,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [_deviceShadow(context)],
      ),
      child: Container(
        padding: EdgeInsets.all(inset),
        decoration: BoxDecoration(
          color: const Color(0xFF090B0C),
          borderRadius: BorderRadius.circular(radius - 3),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius - inset - 3),
          child: child,
        ),
      ),
    );
  }
}

class _WebResult extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Row(
        children: [
          Container(
            width: 142,
            color: AppColors.sidebar,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                const Text(
                  'gUSo',
                  style: TextStyle(
                    fontSize: 26,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                for (final (icon, label) in [
                  (Icons.image_search, 'Classify'),
                  (Icons.menu_book_outlined, 'Seaweed Guide'),
                  (Icons.history, 'History'),
                ])
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: label == 'Classify' ? AppColors.primaryDark : null,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(icon, color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            label,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                const Spacer(),
                const Text(
                  'Settings',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 104, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: [
                  const _Line(
                    'Classification Result',
                    style: TextStyle(fontSize: 24),
                  ),
                  const Row(
                    spacing: 8,
                    children: [
                      _Metric(
                        Icons.eco_outlined,
                        'Target seaweed',
                        'Kappaphycus',
                      ),
                      _Metric(Icons.star_border, 'Quality grade', 'Fresh'),
                      _Metric(Icons.bar_chart, 'Confidence', '89.35%'),
                    ],
                  ),
                  const _Line('Summary', style: TextStyle(fontSize: 17)),
                  const _Line(
                    'Classification successful.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const Divider(height: 1, color: Colors.white24),
                  const _Line(
                    'Image Characteristics',
                    style: TextStyle(fontSize: 21),
                  ),
                  const Row(
                    spacing: 8,
                    children: [
                      _Metric(
                        Icons.palette_outlined,
                        'Dominant color',
                        'Green',
                      ),
                      _Metric(Icons.texture, 'Visual texture', 'High detail'),
                      _Metric(Icons.image_outlined, 'Photo quality', 'Good'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.icon, this.label, this.value);
  final IconData icon;
  final String label, value;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: Colors.white24),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            _Line(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            _Line(value, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.text, {required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, style: style),
    );
  }
}

class _MobileUpload extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 52,
            height: 9,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 15),
          const Text('Classify Seaweed', style: TextStyle(fontSize: 17)),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Ready to check your seaweed quality today?',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/carousel/carousel_2.jpg',
                width: 166,
                height: 82,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.primaryDark),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 150,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        color: AppColors.primary,
                        size: 34,
                      ),
                      Text(
                        'Upload Seaweed Image',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13),
                      ),
                      Text(
                        'Choose a photo or use your camera',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Icon(Icons.image_search, color: AppColors.primary, size: 20),
                Icon(Icons.menu_book_outlined, color: Colors.white70, size: 18),
                Icon(Icons.history, color: Colors.white70, size: 18),
                Icon(Icons.settings_outlined, color: Colors.white70, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
