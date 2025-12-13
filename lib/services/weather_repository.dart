import 'package:flutter/foundation.dart';
import '../models/weather_model.dart';
import 'weather_service.dart';
import 'database_helper.dart';

class WeatherRepository {
  final WeatherService _service = WeatherService();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// Fetches weather data.
  /// Strategy:
  /// 1. Try to fetch from API (using lat, long).
  /// 2. If successful, save to DB and return.
  /// 3. If API fails, try to load from DB.
  /// 4. If DB is empty, rethrow exception or return null.
  Future<WeatherModel?> getWeather(double lat, double long) async {
    try {
      // 1. Try API
      final latestWeather = await _service.fetchCurrentWeather(lat, long);

      // 2. Save to DB (Single Source of Truth Update)
      await _dbHelper.cacheWeather(latestWeather);

      return latestWeather;
    } catch (e) {
      // 3. Fallback to DB
      debugPrint("Repository: API failed ($e), checking cache...");

      final cachedWeather = await _dbHelper.getCachedWeather();
      if (cachedWeather != null) {
        return cachedWeather;
      } else {
        // 4. No cache available
        debugPrint("Repository: No cache found.");
        throw Exception(
          "No internet and no cached weather data. Original error: $e",
        );
      }
    }
  }
}
