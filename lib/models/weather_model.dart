class Weather {
  final String city;
  final String description;
  final double temp;
  final double humidity;
  final double windSpeed;
  final double lat;
  final double lon;

  Weather({
    required this.city,
    required this.description,
    required this.temp,
    required this.humidity,
    required this.windSpeed,
    required this.lat,
    required this.lon,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      city: json['name'],
      description: json['weather'][0]['description'],
      temp: (json['main']['temp'] as num).toDouble(),
      humidity: (json['main']['humidity'] as num).toDouble(),
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      lat: (json['coord']['lat'] as num).toDouble(),
      lon: (json['coord']['lon'] as num).toDouble(),
    );
  }
}
