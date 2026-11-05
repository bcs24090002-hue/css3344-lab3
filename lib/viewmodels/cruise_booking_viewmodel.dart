import 'package:flutter/foundation.dart';

import '../models/cruise_destination.dart';

class CruiseBookingViewModel extends ChangeNotifier {
  CruiseBookingViewModel(this.destination)
    : selectedDate = DateTime.now(),
      selectedPackage = destination.packages.first;

  final CruiseDestination destination;
  DateTime selectedDate;
  String selectedPackage;
  bool isDarkMode = false;
  int starCount = 41;
  bool isStarred = false;

  void selectDate(DateTime date) {
    selectedDate = date;
    notifyListeners();
  }

  void selectPackage(String package) {
    selectedPackage = package;
    notifyListeners();
  }

  void toggleTheme(bool enabled) {
    isDarkMode = enabled;
    notifyListeners();
  }

  void toggleStar() {
    isStarred = !isStarred;
    starCount += isStarred ? 1 : -1;
    notifyListeners();
  }
}
