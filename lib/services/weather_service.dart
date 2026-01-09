import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:simple_weather_flutter_app/models/pollution_model.dart';
import 'package:simple_weather_flutter_app/models/weather_model.dart';

class WeatherService {
  static const String apiKey = "9598b54d533cb9d355afa9a67ba9f883";
  static const String baseUrl = "https://api.openweathermap.org/data/2.5";

  // GET WEATHER BY LOCATION FROM SEARCH
  static Future<Weather> getWeather(String location) async {
    final url = Uri.parse(
      '$baseUrl/weather?q=$location&appid=$apiKey&units=metric',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      log(response.body);
      return Weather.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load weather');
    }
  }

  // GET WEATHER BY COORDINATES
  static Future<Weather> getWeatherByCoords(double lat, double lon) async {
    final url = Uri.parse(
      '$baseUrl/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      log(response.body);
      return Weather.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load weather');
    }
  }

  // GET AIR QUALITY BY COORDINATES
  static Future<Pollution> getPollution(double lat, double lon) async {
    final url = Uri.parse(
      '$baseUrl/air_pollution?lat=$lat&lon=$lon&appid=$apiKey',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      log(response.body);
      return Pollution.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load pollution');
    }
  }
}
