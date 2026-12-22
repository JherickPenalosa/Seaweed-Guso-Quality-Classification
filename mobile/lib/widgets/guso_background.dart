import 'package:flutter/material.dart';

class GusoBackground extends StatelessWidget {
  const GusoBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF061A06), Color(0xFF0B300B), Color(0xFF051505)],
          stops: [0, .52, 1],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned(
            left: -145,
            top: -100,
            child: CircleAvatar(
              radius: 175,
              backgroundColor: Color(0x0B7BDF50),
            ),
          ),
          const Positioned(
            right: -205,
            bottom: -160,
            child: CircleAvatar(
              radius: 215,
              backgroundColor: Color(0x0D7BDF50),
            ),
          ),
          Positioned(
            right: -95,
            top: -36,
            child: Transform.rotate(
              angle: -.18,
              child: Container(
                width: 320,
                height: 106,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(60),
                  border: Border.all(color: const Color(0x147BDF50)),
                ),
              ),
            ),
          ),
          Positioned(
            left: -55,
            bottom: 10,
            child: ExcludeSemantics(
              child: Transform.rotate(
                angle: -.48,
                child: const Icon(
                  Icons.eco_rounded,
                  size: 220,
                  color: Color(0x0D7BDF50),
                ),
              ),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}
