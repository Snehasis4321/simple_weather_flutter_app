class Pollution {
  final int aqi;

  Pollution({required this.aqi});

  factory Pollution.fromJson(Map<String, dynamic> json) {
    return Pollution(aqi: json['list'][0]['main']['aqi']);
  }
}
