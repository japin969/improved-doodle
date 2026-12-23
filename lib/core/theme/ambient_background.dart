import 'package:flutter/material.dart';

/// Background ambient gelap dengan glow radial halus (tanpa blur).
///
/// Base #08080C + ungu #3B1D6E 18% pojok kiri-atas + biru #0E2A47 12%
/// pojok kanan-bawah. Menggunakan RadialGradient (bukan BackdropFilter/blur).
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF08080C),
            Color(0xFF0B0B12),
            Color(0xFF08080C),
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: -140,
            left: -140,
            child: Container(
              width: 460,
              height: 460,
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  colors: <Color>[
                    Color(0x303B1D6E),
                    Color(0x003B1D6E),
                  ],
                  stops: <double>[0.0, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -160,
            right: -140,
            child: Container(
              width: 500,
              height: 500,
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  colors: <Color>[
                    Color(0x1F0E2A47),
                    Color(0x000E2A47),
                  ],
                  stops: <double>[0.0, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
