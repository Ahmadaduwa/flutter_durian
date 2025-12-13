import '../models/durian_stage.dart';

class CropPlan {
  final DateTime bloomDate;
  final DateTime harvestDate;
  final DateTime selectedDate;
  final DurianStage inputStage;

  CropPlan({
    required this.bloomDate,
    required this.harvestDate,
    required this.selectedDate,
    required this.inputStage,
  });
}

class PhenologyCalculator {
  /// Monthong harvest is approx 120 days after bloom
  static const int _harvestDaysAfterBloom = 120;

  /// Calculates the crop plan based on user input.
  ///
  /// [inputStage] - The visual stage the user sees today.
  /// [selectedDate] - The date associated with that observation (usually today).
  static CropPlan calculatePlan(DurianStage inputStage, DateTime selectedDate) {
    // 1. Find the Reference Bloom Date (Day 0)
    // Formula: BloomDate = SelectedDate - StageOffset
    // Example: If today is "Young Fruit" (+40 days), BloomDate was 40 days ago.
    final bloomDate = selectedDate.subtract(
      Duration(days: inputStage.dayOffset),
    );

    // 2. Calculate Harvest Date
    // Formula: HarvestDate = BloomDate + 120
    final harvestDate = bloomDate.add(
      const Duration(days: _harvestDaysAfterBloom),
    );

    return CropPlan(
      bloomDate: bloomDate,
      harvestDate: harvestDate,
      selectedDate: selectedDate,
      inputStage: inputStage,
    );
  }
}
