import 'package:flutter/material.dart';

class ButtonSection extends StatelessWidget {
  const ButtonSection({super.key, required this.onAction});

  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ActionButton(
            color: color,
            icon: Icons.call,
            label: 'CALL',
            onTap: onAction,
          ),
          _ActionButton(
            color: color,
            icon: Icons.near_me,
            label: 'ROUTE',
            onTap: onAction,
          ),
          _ActionButton(
            color: color,
            icon: Icons.share,
            label: 'SHARE',
            onTap: onAction,
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Color color;
  final IconData icon;
  final String label;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => onTap(label),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
