class CityWeather {
  final String city;
  final double temperature;
  final String icon; // صورة الطقس من API
  final int population; // عدد السكان
  bool isFavorite;
  String note;

  CityWeather({
    required this.city,
    required this.temperature,
    required this.icon,
    required this.population,
    this.isFavorite = false,
    this.note = "",
  });
}
