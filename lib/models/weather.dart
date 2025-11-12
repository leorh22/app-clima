class Weather {
  final String city;
  final double tempC;
  final String description;
  final int humidity;
  final double windMs;

  Weather({
    required this.city,
    required this.tempC,
    required this.description,
    required this.humidity,
    required this.windMs,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? '').toString();
    final main = json['main'] as Map<String, dynamic>? ?? {};
    final weatherList = (json['weather'] as List?) ?? [];
    final weather0 = weatherList.isNotEmpty ? (weatherList.first as Map) : {};
    final wind = json['wind'] as Map<String, dynamic>? ?? {};

    return Weather(
      city: name,
      tempC: (main['temp'] ?? 0).toDouble(),
      description: (weather0['description'] ?? '').toString(),
      humidity: (main['humidity'] ?? 0).toInt(),
      windMs: (wind['speed'] ?? 0).toDouble(),
    );
  }
}