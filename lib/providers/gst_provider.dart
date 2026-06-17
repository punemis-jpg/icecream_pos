import 'package:flutter/material.dart';

class GstProvider extends ChangeNotifier {
  double _gstPercent = 5.0;

  double get gstPercent => _gstPercent;

  void updateGst(double value) {
    _gstPercent = value;
    notifyListeners();
  }
}