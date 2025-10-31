import 'package:flutter/material.dart';

import '../utils/icon_utils.dart';

class AccentIcon extends StatelessWidget {
  const AccentIcon({
    super.key,
    required this.iconName,
    required this.color,
    this.width = 112,
    this.circleSize = 56,
  });

  final String iconName;
  final Color color;
  final double width;
  final double circleSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        child: Center(
          child: Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2.5),
            ),
            alignment: Alignment.center,
            child: Icon(
              iconFromName(iconName),
              color: color,
              size: circleSize - 26,
            ),
          ),
        ),
      ),
    );
  }
}
