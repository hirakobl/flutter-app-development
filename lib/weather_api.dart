import 'dart:convert';

import 'package:http/http.dart' as http;

enum City {
  chita('Чита', 52.04, 113.49),
  ulanUde('Улан-Удэ', 51.83, 107.58),
  irkutsk('Иркутск', 52.29, 104.30),
  moscow('Москва', 55.75, 37.62),
  petersburg('Санкт-Петербург', 59.94, 30.31);

  const City(this.label, this.latitude, this.longitude);
  final String label;
  final double latitude;
  final double longitude;

  Uri get radar => Uri.parse(
    'https://www.windy.com/-Weather-radar-radar?radar,$latitude,$longitude,7',
  );
}

class WeatherReport {
  const WeatherReport(
    this.city,
    this.temperature,
    this.humidity,
    this.chance,
    this.observed,
    this.forecastHour,
  );

  final City city;
  final double temperature;
  final int humidity;
  final int chance;
  final String observed;
  final String forecastHour;

  Map<String, Object> toJson() => {
    'city': city.name,
    'temperature': temperature,
    'humidity': humidity,
    'chance': chance,
    'observed': observed,
    'forecastHour': forecastHour,
  };

  factory WeatherReport.fromJson(Map<String, dynamic> data) => WeatherReport(
    City.values.byName(data['city'] as String),
    (data['temperature'] as num).toDouble(),
    data['humidity'] as int,
    data['chance'] as int,
    data['observed'] as String,
    data['forecastHour'] as String,
  );
}

class WeatherApi {
  Future<WeatherReport> fetch(City city) async {
    final url = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': city.latitude.toString(),
      'longitude': city.longitude.toString(),
      'current': 'temperature_2m,relative_humidity_2m',
      'hourly': 'precipitation_probability',
      'timezone': 'auto',
      'forecast_days': '2',
    });
    final response = await http.get(url).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Open-Meteo: HTTP ${response.statusCode}',
        url,
      );
    }
    return parse(
      city,
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
  }

  static WeatherReport parse(City city, Map<String, dynamic> data) {
    final current = data['current'] as Map<String, dynamic>;
    final hourly = data['hourly'] as Map<String, dynamic>;
    final observed = current['time'] as String;
    final times = (hourly['time'] as List).cast<String>();
    final chances = hourly['precipitation_probability'] as List;
    // Both timestamp series use the city's local time and the same ISO format.
    final index = times.indexWhere((time) => time.compareTo(observed) >= 0);
    if (index < 0 || index >= chances.length || chances[index] is! int) {
      throw const FormatException('Нет почасового прогноза осадков');
    }
    final chance = chances[index] as int;
    if (chance < 0 || chance > 100) {
      throw const FormatException('Неверный процент');
    }
    return WeatherReport(
      city,
      (current['temperature_2m'] as num).toDouble(),
      current['relative_humidity_2m'] as int,
      chance,
      observed,
      times[index],
    );
  }
}
