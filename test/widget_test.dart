import 'package:flutter_test/flutter_test.dart';
import 'package:first_flutter_app/main.dart';
import 'package:first_flutter_app/models/cruise_destination.dart';
import 'package:first_flutter_app/viewmodels/cruise_booking_viewmodel.dart';

void main() {
  testWidgets('Cruise screen shows destination and booking controls', (
    tester,
  ) async {
    const destination = CruiseDestination(
      name: 'Rajang River Cruise',
      location: 'Sibu, Sarawak, Malaysia',
      description: 'A cruise along the Rajang River.',
      imagePath: 'assets/images/rajang_river.png',
      packages: ['Private River Cruise', 'Sunset Cruise'],
    );
    final viewModel = CruiseBookingViewModel(destination);

    await tester.pumpWidget(CruiseBookingApp(viewModel: viewModel));

    expect(find.text('Rajang River Cruise'), findsWidgets);
    expect(find.text('Sibu, Sarawak, Malaysia'), findsOneWidget);
    expect(find.text('Plan your cruise'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
  });
}
