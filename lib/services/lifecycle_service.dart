class LifecycleService {
  static int calculateDaysSinceFlowering(int floweringDateTimestamp) {
    final now = DateTime.now();
    // Reset time to midnight to calculate full days
    final today = DateTime(now.year, now.month, now.day);

    final floweringDate = DateTime.fromMillisecondsSinceEpoch(
      floweringDateTimestamp,
    );
    final floweringDay = DateTime(
      floweringDate.year,
      floweringDate.month,
      floweringDate.day,
    );

    return today.difference(floweringDay).inDays;
  }

  static String getStageKey(int days) {
    if (days >= 20 && days < 60) {
      return 'stage_egg'; // Day 20-59
    } else if (days >= 60 && days < 110) {
      return 'stage_milk'; // Day 60-109
    } else if (days >= 110 && days <= 120) {
      return 'stage_harvest'; // Day 110-120
    } else if (days > 120) {
      return 'stage_harvest'; // Assuming harvest continues or post-harvest
    } else {
      return 'stage_growing'; // Day 0-19
    }
  }

  static String getAdviceKey(int days) {
    if (days >= 0 && days < 20) {
      return 'advice_water_2_days';
    } else if (days >= 60 && days < 110) {
      return 'advice_increase_water';
    } else if (days >= 110) {
      return 'advice_check_harvest';
    } else if (days >= 20 && days < 60) {
      // Between Day 20 and 60, general advice or continue watering?
      // Original request didn't specify, defaulting to monitor or previous advice if applicable.
      // For simplicity and based on "Water every 2 days for 15-20 minutes" for Day 0-20,
      // and "Increase water..." for Day 60+, let's assume standard care in between.
      return 'advice_water_2_days'; // Continuing similar care until expansion phase
    } else {
      return 'advice_monitor';
    }
  }
}
