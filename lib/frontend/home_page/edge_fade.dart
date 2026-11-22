import 'package:flutter/material.dart';

class EdgeFade extends StatelessWidget {
  final Widget child;
  final double fadeSize;
  final bool top;
  final bool bottom;
  final bool left;
  final bool right;

  const EdgeFade({
    super.key, 
    required this.child, 
    this.fadeSize = 28,
    this.top = true,
    this.bottom = true,
    this.left = true,
    this.right = true,
  });

  Shader _mask(Rect bounds, Axis axis, bool start, bool end) {
    final vertical = axis == Axis.vertical;
    final length = vertical ? bounds.height : bounds.width;
    final edge = (fadeSize / length).clamp(0.0, 0.5);

    return LinearGradient(
      begin: vertical ? Alignment.topCenter : Alignment.centerLeft,
      end: vertical ? Alignment.bottomCenter : Alignment.centerRight,
      colors: [
        start ? Colors.transparent : Colors.black,
        Colors.black,
        Colors.black,
        end ? Colors.transparent: Colors.black,
      ],
      stops: [0, edge, 1 - edge, 1],
    ).createShader(bounds);
  }

  @override
  Widget build(BuildContext context) {
    var result = child;

    if (left || right) {
      result = ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => _mask(bounds, Axis.horizontal, left, right),
        child: result,
      );
    }
    if (top || bottom){
      result = ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => _mask(bounds, Axis.vertical, top, bottom),
        child: result,
      );
    }
    return result;
  }
}