import 'package:flutter/material.dart';

class RecipeImage extends StatelessWidget {
  final String url;
  final double width;
  final double height;
  final BoxFit fit;

  const RecipeImage(
    this.url, {
    super.key,
    this.width = double.infinity,
    this.height = double.infinity,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) => Image(
    image: url.startsWith('assets/') ? AssetImage(url) : NetworkImage(url),
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (_, _, _) => SizedBox(
      width: width,
      height: height,
      child: const Icon(Icons.restaurant, color: Colors.grey),
    ),
  );
}
