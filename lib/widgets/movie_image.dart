import 'package:flutter/material.dart';

class MovieImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? fallback;

  const MovieImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    final imagePath = path.trim();
    final placeholder =
        fallback ??
        Container(
          color: const Color(0xFF2A2A2A),
          child: const Center(
            child: Icon(Icons.movie, color: Color(0xFFE50914)),
          ),
        );

    if (imagePath.isEmpty) return placeholder;

    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return Image.network(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => placeholder,
      );
    }

    return Image.asset(
      imagePath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
