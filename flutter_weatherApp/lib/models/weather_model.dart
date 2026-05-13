class WeatherForecast {
  final String cityName;
  final List<WeatherItem> items;

  WeatherForecast({required this.cityName, required this.items});

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    var list = json['list'] as List;
    List<WeatherItem> itemsList = list.map((i) => WeatherItem.fromJson(i)).toList();

    return WeatherForecast(
      cityName: json['city']['name'],
      items: itemsList,
    );
  }
}

class WeatherItem {
  final DateTime date;
  final double temp;
  final double tempMin;
  final double tempMax;
  final String description;
  final String icon;

  WeatherItem({
    required this.date,
    required this.temp,
    required this.tempMin,
    required this.tempMax,
    required this.description,
    required this.icon,
  });

  factory WeatherItem.fromJson(Map<String, dynamic> json) {
    var weather = json['weather'][0];
    return WeatherItem(
      date: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000, isUtc: true).toLocal(),
      temp: json['main']['temp'].toDouble(),
      tempMin: json['main']['temp_min'].toDouble(),
      tempMax: json['main']['temp_max'].toDouble(),
      description: weather['description'],
      icon: weather['icon'],
    );
  }
}
