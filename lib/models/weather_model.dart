class WeatherModel {
  final double temperature;
  final double humidity;
  final int timestamp; // Time of data fetch

  WeatherModel({
    required this.temperature,
    required this.humidity,
    required this.timestamp,
  });

  // From Open-Meteo JSON
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    // Navigate to 'current' or 'current_weather' depending on API version,
    // but the prompt asked for `current=temperature_2m,relative_humidity_2m`
    // The response structure for `https://api.open-meteo.com/v1/forecast?latitude=...&longitude=...&current=temperature_2m,relative_humidity_2m` is:
    // { "current": { "time": "...", "interval": 900, "temperature_2m": 25.0, "relative_humidity_2m": 60 } }

    final current = json['current'];
    return WeatherModel(
      temperature: (current['temperature_2m'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toDouble(),
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
  }

  // To/From Map for Database
  Map<String, dynamic> toMap() {
    return {
      'id': 0, // Single row
      'temperature': temperature,
      'humidity': humidity,
      'timestamp': timestamp,
    };
  }

  factory WeatherModel.fromMap(Map<String, dynamic> map) {
    return WeatherModel(
      temperature: map['temperature'],
      humidity: map['humidity'],
      timestamp: map['timestamp'],
    );
  }
}
