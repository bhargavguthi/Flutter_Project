

import 'package:flutter/material.dart';
import 'dart:math';
import 'package:provider/provider.dart';

void main() {
  runApp(const WeatherApp());
}

/// Represents the visual theme for a specific weather condition.
class WeatherTheme {
  final IconData icon;
  final Color iconColor;
  final List<Color> backgroundGradient;
  final Color appBarColor;
  final Color textColor;
  final Color buttonColor;

  WeatherTheme({
    required this.icon,
    required this.iconColor,
    required this.backgroundGradient,
    required this.appBarColor,
    required this.textColor,
    required this.buttonColor,
  });
}

/// Manages the weather data and its associated theme, notifying listeners of changes.
class WeatherModel extends ChangeNotifier {
  String _city;
  String _condition;
  int _temperature;
  WeatherTheme _currentTheme;

  // Initialize with specific default values for a good initial user experience.
  WeatherModel()
      : _city = "London",
        _condition = "Cloudy",
        _temperature = 20, // A representative temperature for Cloudy
        _currentTheme = _themes["Cloudy"]!;

  String get city => _city;
  String get condition => _condition;
  int get temperature => _temperature;
  WeatherTheme get currentTheme => _currentTheme;

  // List of possible weather conditions.
  static final List<String> _conditions = <String>[
    "Sunny",
    "Cloudy",
    "Rainy",
    "Windy",
    "Stormy",
    "Snowy"
  ];

  // Static map defining themes for each weather condition.
  static final Map<String, WeatherTheme> _themes = <String, WeatherTheme>{
    "Sunny": WeatherTheme(
      icon: Icons.sunny,
      iconColor: Colors.amber.shade700,
      backgroundGradient: <Color>[Colors.yellow.shade50, Colors.orange.shade100],
      appBarColor: Colors.amber.shade600,
      textColor: Colors.deepOrange.shade700,
      buttonColor: Colors.orange.shade500,
    ),
    "Cloudy": WeatherTheme(
      icon: Icons.cloud,
      iconColor: Colors.blueGrey.shade500,
      backgroundGradient: <Color>[Colors.blueGrey.shade100, Colors.grey.shade300],
      appBarColor: Colors.grey.shade700,
      textColor: Colors.blueGrey.shade800,
      buttonColor: Colors.grey.shade500,
    ),
    "Rainy": WeatherTheme(
      icon: Icons.umbrella,
      iconColor: Colors.blue.shade700,
      backgroundGradient: <Color>[Colors.blue.shade200, Colors.indigo.shade400],
      appBarColor: Colors.indigo.shade600,
      textColor: Colors.blueGrey.shade900,
      buttonColor: Colors.indigo.shade400,
    ),
    "Windy": WeatherTheme(
      icon: Icons.air,
      iconColor: Colors.lightBlue.shade600,
      backgroundGradient: <Color>[Colors.lightBlue.shade100, Colors.cyan.shade200],
      appBarColor: Colors.cyan.shade600,
      textColor: Colors.teal.shade800,
      buttonColor: Colors.lightBlue.shade400,
    ),
    "Stormy": WeatherTheme(
      icon: Icons.thunderstorm,
      iconColor: Colors.deepPurple.shade700,
      backgroundGradient: <Color>[Colors.blueGrey.shade300, Colors.deepPurple.shade300],
      appBarColor: Colors.deepPurple.shade800,
      textColor: Colors.grey.shade900,
      buttonColor: Colors.deepPurple.shade500,
    ),
    "Snowy": WeatherTheme(
      icon: Icons.ac_unit,
      iconColor: Colors.blue.shade400,
      backgroundGradient: <Color>[Colors.lightBlue.shade100, Colors.blue.shade200],
      appBarColor: Colors.blue.shade400,
      textColor: Colors.blueGrey.shade700,
      buttonColor: Colors.lightBlue.shade300,
    ),
  };

  /// Updates the weather condition, temperature, city, and theme.
  void updateWeather(String newCity) {
    final Random random = Random();
    _city = newCity.isEmpty ? "Unknown City" : newCity;
    _condition = _conditions[random.nextInt(_conditions.length)];
    _temperature = 15 + random.nextInt(20); // Temperature range: 15–35°C
    _currentTheme = _themes[_condition]!; // Get theme based on selected condition
    notifyListeners(); // Notify all listening widgets to rebuild
  }
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<WeatherModel>(
      create: (BuildContext context) => WeatherModel(),
      builder: (BuildContext context, Widget? child) => const MaterialApp(
        debugShowCheckedModeBanner: false,
        title: "QuickForecast",
        home: WeatherHome(),
      ),
    );
  }
}

class WeatherHome extends StatefulWidget {
  const WeatherHome({super.key});

  @override
  State<WeatherHome> createState() => _WeatherHomeState();
}

class _WeatherHomeState extends State<WeatherHome> {
  final TextEditingController _cityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // No initial weather update call needed here as WeatherModel is initialized with valid data.
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the WeatherModel for changes to update the UI
    final WeatherModel weatherModel = context.watch<WeatherModel>();
    final WeatherTheme theme = weatherModel.currentTheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.backgroundGradient,
          ),
        ),
        child: CustomScrollView(
          slivers: <Widget>[
            SliverAppBar(
              floating: true,
              pinned: true,
              snap: true,
              backgroundColor: theme.appBarColor,
              title: const Text(
                "QuickForecast",
                style: TextStyle(color: Colors.white),
              ),
              centerTitle: true,
              elevation: 4.0,
            ),
            SliverToBoxAdapter(
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          theme.icon,
                          size: 100,
                          color: theme.iconColor,
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _cityController,
                          decoration: InputDecoration(
                            labelText: "Enter City Name",
                            labelStyle: TextStyle(color: theme.textColor.withOpacity(0.7)),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            prefixIcon: Icon(Icons.location_city, color: theme.buttonColor),
                            fillColor: Colors.white.withOpacity(0.8),
                            filled: true,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: theme.appBarColor, width: 2),
                            ),
                          ),
                          style: TextStyle(color: theme.textColor),
                          cursorColor: theme.appBarColor,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () =>
                              weatherModel.updateWeather(_cityController.text),
                          icon: const Icon(Icons.cloud_sync, color: Colors.white),
                          label: const Text(
                            "Get Weather",
                            style: TextStyle(color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.buttonColor,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 25, vertical: 12),
                            textStyle: const TextStyle(fontSize: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 5.0,
                          ),
                        ),
                        const SizedBox(height: 40),
                        Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 8,
                          color: Colors.white.withOpacity(0.9),
                          child: Container(
                            padding: const EdgeInsets.all(25),
                            width: double.infinity, // Card takes full width
                            child: Column(
                              children: <Widget>[
                                Text(
                                  weatherModel.city,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: theme.textColor,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  "${weatherModel.temperature}°C",
                                  style: TextStyle(
                                    fontSize: 50,
                                    fontWeight: FontWeight.bold,
                                    color: theme.textColor,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  weatherModel.condition,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w500,
                                    color: theme.textColor,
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
            ),
          ],
        ),
      ),
    );
  }
}