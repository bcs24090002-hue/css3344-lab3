import 'package:flutter/material.dart';

import 'models/cruise_destination.dart';
import 'viewmodels/cruise_booking_viewmodel.dart';
import 'views/cruise_booking_screen.dart';

void main() {
  final destination = CruiseDestination(
    name: 'Rajang River Cruise',
    location: 'Sibu, Sarawak, Malaysia',
    description:
        'Discover the life of Sarawak’s longest river on a relaxing cruise '
        'from Sibu. See traditional riverfront villages, lively boat traffic, '
        'and the green banks of the Rajang while learning about the heritage '
        'of the communities who call the river home.',
    imagePath: 'assets/images/rajang_river.png',
    packages: const [
      'Private River Cruise',
      'Sunset Cruise',
      'Sunrise Cruise',
      'Rural Cruise',
      'SMI Park Cruise',
    ],
  );
  runApp(CruiseBookingApp(viewModel: CruiseBookingViewModel(destination)));
}

class CruiseBookingApp extends StatelessWidget {
  const CruiseBookingApp({super.key, required this.viewModel});

  final CruiseBookingViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Rajang River Cruise',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF167D79),
            brightness: viewModel.isDarkMode
                ? Brightness.dark
                : Brightness.light,
          ),
        ),
        home: CruiseBookingScreen(viewModel: viewModel),
      ),
    );
  }
}
