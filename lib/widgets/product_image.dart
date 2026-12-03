import 'dart:convert';
import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  final String url;
  final double? width, height;
  final BoxFit fit;
  const ProductImage(this.url, {super.key, this.width, this.height, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const Center(child: Icon(Icons.image, size: 40));
    if (url.startsWith('data:')) {
      return Image.memory(base64Decode(url.split(',').last),
          width: width, height: height, fit: fit, gaplessPlayback: true);
    }
    return Image.network(url, width: width, height: height, fit: fit);
  }
}
