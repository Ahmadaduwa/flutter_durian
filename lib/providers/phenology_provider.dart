import 'package:flutter/material.dart';
import '../models/durian_stage.dart';
import '../services/phenology_calculator.dart';

class PhenologyProvider extends ChangeNotifier {
  DurianStage _selectedStage = DurianStage.bloom; // Default
  DateTime _selectedDate = DateTime.now();
  CropPlan? _currentPlan;

  DurianStage get selectedStage => _selectedStage;
  DateTime get selectedDate => _selectedDate;
  CropPlan? get currentPlan => _currentPlan;

  PhenologyProvider() {
    _calculate(); // Initial calculation
  }

  void updateStage(DurianStage newStage) {
    _selectedStage = newStage;
    _calculate();
    notifyListeners();
  }

  void updateDate(DateTime newDate) {
    _selectedDate = newDate;
    _calculate();
    notifyListeners();
  }

  void _calculate() {
    _currentPlan = PhenologyCalculator.calculatePlan(_selectedStage, _selectedDate);
  }
}
