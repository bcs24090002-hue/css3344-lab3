import 'package:flutter/material.dart';

class PreferenceSection extends StatelessWidget {
  const PreferenceSection({
    super.key,
    required this.selectedDate,
    required this.selectedPackage,
    required this.packages,
    required this.isDarkMode,
    required this.onDateTap,
    required this.onPackageChanged,
    required this.onThemeChanged,
  });

  final DateTime selectedDate;
  final String selectedPackage;
  final List<String> packages;
  final bool isDarkMode;
  final VoidCallback onDateTap;
  final ValueChanged<String> onPackageChanged;
  final ValueChanged<bool> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    final dateLabel =
        '${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}';
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Plan your cruise',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(height: 24),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Visit date'),
              subtitle: Text(dateLabel),
              trailing: const Icon(Icons.chevron_right),
              onTap: onDateTap,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: selectedPackage,
              decoration: const InputDecoration(
                labelText: 'Cruise package',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.directions_boat_outlined),
              ),
              items: packages
                  .map(
                    (package) =>
                        DropdownMenuItem(value: package, child: Text(package)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) onPackageChanged(value);
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Dark mode'),
              subtitle: const Text('Switch the app appearance'),
              secondary: const Icon(Icons.dark_mode_outlined),
              value: isDarkMode,
              onChanged: onThemeChanged,
            ),
          ],
        ),
      ),
    );
  }
}
