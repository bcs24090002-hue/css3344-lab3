import 'package:flutter/material.dart';

class TitleSection extends StatelessWidget {
  const TitleSection({
    super.key,
    required this.name,
    required this.location,
    required this.starCount,
    required this.isStarred,
    required this.onStarTap,
  });

  final String name;
  final String location;
  final int starCount;
  final bool isStarred;
  final VoidCallback onStarTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 17,
                      color: colors.secondary,
                    ),
                    const SizedBox(width: 3),
                    Expanded(child: Text(location)),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: isStarred ? 'Remove your star' : 'Add your star',
            onPressed: onStarTap,
            icon: Icon(
              isStarred ? Icons.star : Icons.star_border,
              color: Colors.amber.shade700,
              size: 30,
            ),
          ),
          Text(
            '$starCount',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
