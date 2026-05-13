import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'models/weather_model.dart';
import 'services/location_service.dart';
import 'services/weather_service.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '5-Day Forecast',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const WeatherHomePage(),
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final LocationService _locationService = LocationService();
  final WeatherService _weatherService = WeatherService();

  WeatherForecast? _forecast;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchWeatherData();
  }

  Future<void> _fetchWeatherData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final position = await _locationService.getCurrentLocation();
      final forecast = await _weatherService.getFiveDayForecast(
        position.latitude,
        position.longitude,
      );
      if (!mounted) return;
      setState(() {
        _forecast = forecast;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_forecast?.cityName ?? 'Weather Forecast'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _fetchWeatherData,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off, size: 80, color: Colors.redAccent),
              const SizedBox(height: 24),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _fetchWeatherData,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_forecast == null || _forecast!.items.isEmpty) {
      return const Center(child: Text('No weather data available.'));
    }

    // Group items by date to show a nice 5-day view
    Map<String, List<WeatherItem>> groupedForecast = {};
    for (var item in _forecast!.items) {
      final dateStr = DateFormat('yyyy-MM-dd').format(item.date);
      if (groupedForecast.containsKey(dateStr)) {
        groupedForecast[dateStr]!.add(item);
      } else {
        groupedForecast[dateStr] = [item];
      }
    }

    return RefreshIndicator(
      onRefresh: _fetchWeatherData,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: groupedForecast.keys.length,
        itemBuilder: (context, index) {
          String dateStr = groupedForecast.keys.elementAt(index);
          List<WeatherItem> dayItems = groupedForecast[dateStr]!;
          DateTime dayDate = dayItems.first.date;

          String dayName;
          final today = DateTime.now();
          if (dayDate.year == today.year &&
              dayDate.month == today.month &&
              dayDate.day == today.day) {
            dayName = 'Today';
          } else if (dayDate.year == today.year &&
              dayDate.month == today.month &&
              dayDate.day == today.day + 1) {
            dayName = 'Tomorrow';
          } else {
            dayName = DateFormat('EEEE, MMM d').format(dayDate);
          }

          double minTemp = dayItems
              .map((e) => e.tempMin)
              .reduce((a, b) => a < b ? a : b);
          double maxTemp = dayItems
              .map((e) => e.tempMax)
              .reduce((a, b) => a > b ? a : b);

          WeatherItem mainItem = dayItems.firstWhere(
            (item) => item.date.hour >= 11 && item.date.hour <= 15,
            orElse: () => dayItems.first,
          );

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: ExpansionTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              collapsedShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Image.network(
                    'https://openweathermap.org/img/wn/${mainItem.icon}@2x.png',
                    width: 60,
                    height: 60,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.wb_cloudy, size: 60),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dayName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          toBeginningOfSentenceCase(mainItem.description) ??
                              mainItem.description,
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${maxTemp.round()}°',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    '${minTemp.round()}°',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  ),
                ],
              ),
              children: [
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceVariant.withOpacity(0.5),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                  height: 140,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: dayItems.length,
                    itemBuilder: (context, idx) {
                      final hourItem = dayItems[idx];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('hh a').format(hourItem.date),
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Image.network(
                              'https://openweathermap.org/img/wn/${hourItem.icon}.png',
                              width: 40,
                              height: 40,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${hourItem.temp.round()}°',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
