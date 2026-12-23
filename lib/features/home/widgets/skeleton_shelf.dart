import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Bar skeleton gelap (#16161E) dengan shimmer halus.
class SkeletonBar extends StatefulWidget {
  const SkeletonBar({
    super.key,
    this.height = 16,
    this.width = double.infinity,
  });

  final double height;
  final double width;

  @override
  State<SkeletonBar> createState() => _SkeletonBarState();
}

class _SkeletonBarState extends State<SkeletonBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final value = _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: AppTheme.skeleton,
            borderRadius: BorderRadius.circular(6),
            gradient: LinearGradient(
              colors: const <Color>[
                AppTheme.skeleton,
                AppTheme.surfaceElevated,
                AppTheme.skeleton,
              ],
              stops: const <double>[0.0, 0.5, 1.0],
              transform: GradientRotation(value * 3.14159 * 2),
            ),
          ),
        );
      },
    );
  }
}

/// Placeholder satu shelf Home (judul + 3 kartu shimmer gelap).
class SkeletonShelf extends StatelessWidget {
  const SkeletonShelf({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SkeletonBar(height: 21, width: 180),
          const SizedBox(height: 14),
          SizedBox(
            height: 224,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List<Widget>.generate(
                3,
                (index) => Padding(
                  padding: EdgeInsets.only(right: index < 2 ? 14 : 0),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SkeletonBar(height: 148, width: 148),
                      SizedBox(height: 8),
                      SkeletonBar(height: 16, width: 130),
                      SizedBox(height: 4),
                      SkeletonBar(height: 14, width: 100),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
