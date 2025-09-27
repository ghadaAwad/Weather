import 'package:flutter/material.dart';
import '../models/city.dart';
import '../services/weather_service.dart';
import 'favorite_page.dart';

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final TextEditingController _controller = TextEditingController();
  CityWeather? currentCity;
  final List<CityWeather> favorites = [];

  void _searchCity() async {
    if (_controller.text.isEmpty) return;
    try {
      final cityWeather = await WeatherService.fetchWeather(_controller.text);
      setState(() {
        currentCity = cityWeather;
      });
      _controller.clear();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void _toggleFavorite(CityWeather city) {
    setState(() {
      city.isFavorite = !city.isFavorite;
      if (city.isFavorite) {
        if (!favorites.contains(city)) favorites.add(city);
      } else {
        favorites.remove(city);
      }
    });
  }

  void _editNoteDialog(CityWeather city) {
    final noteController = TextEditingController(text: city.note);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Note"),
        content: TextField(
          controller: noteController,
          decoration: const InputDecoration(hintText: "Add note"),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                city.note = noteController.text;
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget _buildFancyCard(CityWeather city) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: LinearGradient(
          colors: [Colors.blue.shade300, Colors.blue.shade800],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 10,
            top: 10,
            child: Image.network(
              "https://openweathermap.org/img/wn/${city.icon}@4x.png",
              width: 120,
              height: 120,
            ),
          ),
          // المحتوى
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  city.city,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "${city.temperature}°C - Pop: ${city.population}",
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                if (city.note.isNotEmpty)
                  Text(
                    "Note: ${city.note}",
                    style: const TextStyle(color: Colors.white60, fontSize: 14),
                  ),
                const Spacer(),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        city.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: city.isFavorite ? Colors.red : Colors.white,
                        size: 28,
                      ),
                      onPressed: () => _toggleFavorite(city),
                    ),
                    const SizedBox(width: 10),
                    IconButton(
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.white,
                        size: 28,
                      ),
                      onPressed: () => _editNoteDialog(city),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.white,
                        size: 28,
                      ),
                      onPressed: () {
                        setState(() {
                          currentCity = null;
                          favorites.remove(city);
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: const Text("Weather App"),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FavoritePage(
                    cities: favorites,
                    onDelete: (city) {
                      setState(() {
                        favorites.remove(city);
                        if (currentCity == city)
                          currentCity!.isFavorite = false;
                      });
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: currentCity == null
            ? const Text(
                "Search for a city...",
                style: TextStyle(fontSize: 18, color: Colors.black87),
              )
            : _buildFancyCard(currentCity!),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: "Enter city...",
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 0,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: _searchCity,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Icon(Icons.search),
            ),
          ],
        ),
      ),
    );
  }
}
