import 'package:flutter/material.dart';

import '../viewmodels/cruise_booking_viewmodel.dart';
import 'widgets/action_bar_widget.dart';
import 'widgets/booking_controls_widget.dart';
import 'widgets/description_widget.dart';
import 'widgets/header_image_widget.dart';
import 'widgets/title_section_widget.dart';

class CruiseBookingScreen extends StatelessWidget {
  const CruiseBookingScreen({super.key, required this.viewModel});

  final CruiseBookingViewModel viewModel;

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: viewModel.selectedDate.isBefore(now)
          ? viewModel.selectedDate
          : now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      helpText: 'SELECT YOUR CRUISE DATE',
    );
    if (date != null) viewModel.selectDate(date);
  }

  void _showActionMessage(BuildContext context, String action) {
    final message = switch (action) {
      'CALL' => 'Sibu visitor information: +60 84-326 888',
      'ROUTE' => 'Cruise departure point: Sibu Waterfront',
      _ => 'Share Rajang River Cruise with your friends',
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rajang River Cruise'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      ),
      body: AnimatedBuilder(
        animation: viewModel,
        builder: (context, _) => OrientationBuilder(
          builder: (context, orientation) {
            if (orientation == Orientation.landscape) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 10, 16),
                      child: Center(
                        child: ImageSection(
                          imagePath: viewModel.destination.imagePath,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: _detailsList(context, compact: true),
                  ),
                ],
              );
            }
            return _detailsList(context);
          },
        ),
      ),
    );
  }

  Widget _detailsList(BuildContext context, {bool compact = false}) {
    final destination = viewModel.destination;
    return ListView(
      padding: EdgeInsets.fromLTRB(compact ? 12 : 16, 12, 16, 24),
      children: [
        if (!compact) ImageSection(imagePath: destination.imagePath),
        TitleSection(
          name: destination.name,
          location: destination.location,
          starCount: viewModel.starCount,
          isStarred: viewModel.isStarred,
          onStarTap: viewModel.toggleStar,
        ),
        ButtonSection(
          onAction: (action) => _showActionMessage(context, action),
        ),
        TextSection(description: destination.description),
        PreferenceSection(
          selectedDate: viewModel.selectedDate,
          selectedPackage: viewModel.selectedPackage,
          packages: destination.packages,
          isDarkMode: viewModel.isDarkMode,
          onDateTap: () => _pickDate(context),
          onPackageChanged: viewModel.selectPackage,
          onThemeChanged: viewModel.toggleTheme,
        ),
      ],
    );
  }
}
