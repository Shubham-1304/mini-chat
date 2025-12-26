import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CircularProfileIcon extends StatelessWidget {
  const CircularProfileIcon({super.key, this.initials, required this.colors, this.radius});

  final String? initials;
  final List<String> colors;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius ?? 48.w,
      height: radius ?? 48.w,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors.map((color) => Color(int.parse(color))).toList(),
        ),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initials ?? '',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
