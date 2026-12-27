import '../common/skeleton_box.dart';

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

/// Actual product screenshots inside responsive device frames.
class LandingDevicePreview extends StatelessWidget {
  const LandingDevicePreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Sample gUSo screens. Review a quality assessment on a laptop or upload a seaweed photo on a phone.',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 840,
          height: 540,
          child: Stack(
            children: [
              Positioned(
                left: 40,
                top: 77,
                width: 726,
                height: 363,
                child: _Frame(
                  radius: 20,
                  inset: 14,
                  child: Image.asset(
                    'assets/images/landing/web-result.png',
                    frameBuilder: skeletonImageFrame,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
              Positioned(
                left: 4,
                top: 436,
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
                top: 82,
                child: CircleAvatar(
                  radius: 3,
                  backgroundColor: Color(0xFF354344),
                ),
              ),
              Positioned(
                right: 14,
                bottom: 32,
                width: 208,
                height: 413,
                child: _Frame(
                  radius: 35,
                  inset: 8,
                  child: Image.asset(
                    'assets/images/landing/mobile-upload.png',
                    frameBuilder: skeletonImageFrame,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ],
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
