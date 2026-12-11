import 'package:material_ui/material_ui.dart';

ThemeData appTheme(Color accent, {Brightness brightness = Brightness.dark}) =>
    ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: brightness,
      ).copyWith(primary: accent),
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFF6F2FA)
          : const Color(0xFF0B0B0E),
      textTheme:
          (brightness == Brightness.light
                  ? ThemeData.light().textTheme
                  : ThemeData.dark().textTheme)
              .merge(
                const TextTheme(
                  headlineMedium: TextStyle(
                    fontFamily: 'Georgia',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
    );

class GlowBackground extends StatelessWidget {
  const GlowBackground({super.key, required this.color, required this.child});
  final Color color;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: const Alignment(-0.9, -1),
        radius: 1.5,
        colors: Theme.of(context).brightness == Brightness.light
            ? [color.withValues(alpha: .22), const Color(0xFFF6F2FA)]
            : [color.withValues(alpha: .32), const Color(0xFF0B0B0E)],
      ),
    ),
    child: child,
  );
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: (light ? Colors.black : Colors.white).withValues(alpha: .05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: light ? Colors.black12 : Colors.white12),
      ),
      child: child,
    );
  }
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(
      fontSize: 11,
      letterSpacing: 2,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .68),
      fontWeight: FontWeight.bold,
    ),
  );
}

Color secondaryTextColor(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface.withValues(alpha: .68);

IconData aestheticIcon(String id) => switch (id) {
  'grunge' => Icons.grain,
  'indie' => Icons.headphones,
  'rock_punk' => Icons.bolt,
  'soft_boy' => Icons.spa_outlined,
  'y2k' => Icons.auto_awesome,
  'dark_academia' => Icons.menu_book,
  'streetwear' => Icons.skateboarding,
  _ => Icons.checkroom,
};
