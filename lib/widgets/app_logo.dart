import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool onDark;
  const AppLogo({super.key, this.size = 40, this.onDark = false});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: onDark
              ? null
              : const LinearGradient(colors: [Color(0xFF43A047), Color(0xFF1B5E20)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          color: onDark ? Colors.white : null,
          borderRadius: BorderRadius.circular(size * .28),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(.18), blurRadius: size * .2, offset: Offset(0, size * .08))],
        ),
        child: Icon(Icons.shopping_basket_rounded, size: size * .58, color: onDark ? const Color(0xFF2E7D32) : Colors.white),
      );
}
