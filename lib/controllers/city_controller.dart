import '../models/city.dart';
import '../services/weather_service.dart';

class CityController {
  List<CityWeather> cities = [];
  final WeatherService _weatherService = WeatherService();

  Future<void> addCityWeather(String name) async {
    final cityWeather = await WeatherService.fetchWeather(name);
    cities.add(cityWeather);
  }

  void deleteCity(CityWeather city) {
    cities.remove(city);
  }

  void updateNote(CityWeather city, String note) {
    city.note = note;
  }

  void toggleFavorite(CityWeather city) {
    city.isFavorite = !city.isFavorite;
  }
}
