import 'package:flutter/material.dart';

class ImageSection extends StatelessWidget {
  const ImageSection({super.key, required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.asset(
        imagePath,
        height: 250,
        width: double.infinity,
        fit: BoxFit.cover,
        semanticLabel: 'Illustration of a boat on the Rajang River',
      ),
    );
  }
}
