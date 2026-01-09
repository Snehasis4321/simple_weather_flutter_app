import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:simple_weather_flutter_app/models/pollution_model.dart';
import 'package:simple_weather_flutter_app/models/weather_model.dart';
import 'package:simple_weather_flutter_app/services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  Weather? weather;
  Pollution? pollution;
  bool isLoading = false;
  final TextEditingController _controller = TextEditingController();

  IconData getWeatherIcon(String description) {
    if (description.contains('clear')) return Icons.wb_sunny;
    if (description.contains('rain')) return Icons.umbrella;
    if (description.contains('snow')) return Icons.ac_unit;
    if (description.contains('cloud')) return Icons.cloud;
    return Icons.wb_cloudy;
  }

  Color getWeatherIconColor(String description) {
    if (description.contains('clear')) return Colors.orange;
    if (description.contains('rain')) return Colors.blue.shade300;
    if (description.contains('snow')) return Colors.white;
    if (description.contains('cloud')) return Colors.grey.shade300;
    return Colors.white;
  }

  String getAqiText(int aqi) {
    switch (aqi) {
      case 1:
        return 'Good';
      case 2:
        return 'Fair';
      case 3:
        return 'Moderate';
      case 4:
        return 'Poor';
      case 5:
        return 'Very Poor';
      default:
        return 'Unknown';
    }
  }

  Color getAqiColor(int aqi) {
    switch (aqi) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.lightGreen;
      case 3:
        return Colors.yellow;
      case 4:
        return Colors.orange;
      case 5:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> fetchWeather(String location) async {
    if (location.trim().isEmpty) return;

    setState(() => isLoading = true);
    try {
      final w = await WeatherService.getWeather(location);
      setState(() {
        weather = w;
        pollution = null;
      });
      await fetchPollution(w.lat, w.lon);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red.shade400,
          ),
        );
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchWeatherByCoords(double lat, double lon) async {
    setState(() => isLoading = true);
    try {
      final w = await WeatherService.getWeatherByCoords(lat, lon);
      final p = await WeatherService.getPollution(lat, lon);
      setState(() {
        weather = w;
        pollution = p;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red.shade400,
          ),
        );
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchPollution(double lat, double lon) async {
    try {
      final p = await WeatherService.getPollution(lat, lon);
      setState(() => pollution = p);
    } catch (e) {
      print("Error on fetching polution $e");
    }
  }

  Future<void> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location services are disabled.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location permissions are denied'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location permissions are permanently denied'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final position = await Geolocator.getCurrentPosition();
    print(position);
    await fetchWeatherByCoords(position.latitude, position.longitude);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Weather App'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentGeometry.topCenter,
            end: AlignmentGeometry.bottomCenter,
            colors: [
              Color(0xFF4A90E2), // Light blue
              Color(0xFF7BB3F0), // Medium blue
              Color(0xFF87CEEB), // Sky blue
              Color(0xFFB0E0E6), // Powder blue
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _controller,
                          style: const TextStyle(color: Colors.white),
                          onFieldSubmitted: (value) => fetchWeather(value),
                          decoration: const InputDecoration(
                            hintText: 'Enter city name...',
                            hintStyle: TextStyle(color: Colors.white70),
                            border: InputBorder.none,
                            prefixIcon: Icon(
                              Icons.search,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: IconButton(
                          onPressed: getCurrentLocation,
                          icon: Icon(Icons.my_location, color: Colors.white),
                          tooltip: 'Use current location',
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 30),
                Expanded(
                  child: isLoading
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                              SizedBox(height: 20),
                              Text(
                                'Loading weather data...',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      : weather != null
                      ? SingleChildScrollView(
                          child: Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(30),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.2),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    // city
                                    Text(
                                      weather!.city,
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    // weather icon
                                    Icon(
                                      getWeatherIcon(
                                        weather!.description.toLowerCase(),
                                      ),
                                      size: 120,
                                      color: getWeatherIconColor(
                                        weather!.description.toLowerCase(),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    // temperature
                                    Text(
                                      '${weather!.temp.round()}°C',
                                      style: const TextStyle(
                                        fontSize: 64,
                                        fontWeight: FontWeight.w300,
                                        color: Colors.white,
                                      ),
                                    ),
                                    // description
                                    Text(
                                      weather!.description.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        letterSpacing: 2,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),

                              // other weather details
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildDetailCard(
                                      'Humidity',
                                      '${weather!.humidity.round()}%',
                                      Icons.water_drop,
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: _buildDetailCard(
                                      'Wind Speed',
                                      '${weather!.windSpeed}m/s',
                                      Icons.air,
                                    ),
                                  ),
                                ],
                              ),

                              // air quality data
                              if (pollution != null) ...[
                                const SizedBox(height: 15),
                                _buildAirQualityCard(),
                              ],
                            ],
                          ),
                        )
                      : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.wb_sunny_outlined,
                                size: 100,
                                color: Colors.white.withOpacity(0.7),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Welcome to Weather App',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Search for a city or use your location\nto get started',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 30),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAirQualityCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: getAqiColor(pollution!.aqi).withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.air,
              color: getAqiColor(pollution!.aqi),
              size: 30,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [
                Text(
                  'Air Quality Index',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 5),
                Text(
                  getAqiText(pollution!.aqi),
                  style: TextStyle(
                    color: getAqiColor(pollution!.aqi),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
