import 'package:flutter_test/flutter_test.dart';
import 'package:durian_leaf_ai/models/durian_stage.dart';
import 'package:durian_leaf_ai/services/phenology_calculator.dart';

void main() {
  group('PhenologyCalculator Tests', () {
    test('Calculates dates correctly for Leaf Prep (Before Bloom)', () {
      final selectedDate = DateTime(2023, 1, 1);
      final stage = DurianStage.leafPrep; // -90 days

      final plan = PhenologyCalculator.calculatePlan(stage, selectedDate);

      // Bloom should be 90 days AFTER selected date
      // Jan 1 + 90 days = ~April 1
      final expectedBloom = selectedDate.add(const Duration(days: 90));
      // Harvest = Bloom + 120
      final expectedHarvest = expectedBloom.add(const Duration(days: 120));

      expect(plan.bloomDate, equals(expectedBloom));
      expect(plan.harvestDate, equals(expectedHarvest));
    });

    test('Calculates dates correctly for Bloom Stage (Day 0)', () {
      final selectedDate = DateTime(2023, 1, 1);
      final stage = DurianStage.bloom; // 0 days

      final plan = PhenologyCalculator.calculatePlan(stage, selectedDate);

      expect(plan.bloomDate, equals(selectedDate));
      expect(
        plan.harvestDate,
        equals(selectedDate.add(const Duration(days: 120))),
      );
    });

    test('Calculates dates correctly for Young Fruit (After Bloom)', () {
      final selectedDate = DateTime(2023, 1, 10);
      final stage = DurianStage.youngFruit; // +40 days

      final plan = PhenologyCalculator.calculatePlan(stage, selectedDate);

      // Bloom was 40 days ago
      final expectedBloom = selectedDate.subtract(const Duration(days: 40));

      expect(plan.bloomDate, equals(expectedBloom));
    });
  });
}
