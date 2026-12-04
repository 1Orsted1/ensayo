import 'package:flutter/material.dart';

/// The V2 "cookie": a soft scalloped badge for highlights and decoration.
class ScallopedShape extends StatelessWidget {
  const ScallopedShape({
    required this.size,
    required this.color,
    this.points = 9,
    this.child,
    super.key,
  });

  final double size;
  final Color color;
  final int points;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: color,
        shape: StarBorder(
          points: points.toDouble(),
          innerRadiusRatio: 0.82,
          pointRounding: 0.5,
          valleyRounding: 0.5,
        ),
      ),
      child: child,
    );
  }
}
