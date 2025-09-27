import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/city.dart';

class WeatherService {
  static const String _weatherApiKey = "c7854ee5845f1a0fa9236f8f9c6eb578";
  static const String _weatherBaseUrl =
      "https://api.openweathermap.org/data/2.5/weather";

  // OpenWeatherMap + GeoDB (للسكان)
  static Future<CityWeather> fetchWeather(String city) async {
    final weatherUrl = Uri.parse(
      "$_weatherBaseUrl?q=$city&appid=$_weatherApiKey&units=metric&lang=en",
    );

    final response = await http.get(weatherUrl);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final cityName = data["name"];
      final temp = data["main"]["temp"].toDouble();
      final icon = data["weather"][0]["icon"];

      // سكان (تقدر تجيبهم من API ثاني أو تحط أرقام افتراضية للتجربة)
      final population = data["id"] % 1000000; // مؤقت

      return CityWeather(
        city: cityName,
        temperature: temp,
        icon: icon,
        population: population,
      );
    } else {
      throw Exception("فشل تحميل الطقس");
    }
  }
}
