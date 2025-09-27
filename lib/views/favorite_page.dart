import 'package:flutter/material.dart';
import '../models/city.dart';

class FavoritePage extends StatefulWidget {
  final List<CityWeather> cities;
  final Function(CityWeather)? onDelete;

  const FavoritePage({super.key, required this.cities, this.onDelete});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  late List<CityWeather> _cities;

  @override
  void initState() {
    super.initState();
    _cities = List.from(widget.cities); // نسخ القائمة لتعديل محلي
  }

  void _deleteCity(CityWeather city) {
    setState(() {
      _cities.remove(city);
    });
    if (widget.onDelete != null) widget.onDelete!(city);
  }

  void _editNoteDialog(CityWeather city) {
    final noteController = TextEditingController(text: city.note);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Edit Note",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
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
          colors: [Colors.purple.shade400, Colors.purple.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          // صورة الطقس
          Positioned(
            right: 10,
            top: 10,
            child: Image.network(
              "https://openweathermap.org/img/wn/${city.icon}@4x.png",
              width: 120,
              height: 120,
            ),
          ),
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
                      onPressed: () {
                        setState(() {
                          city.isFavorite = !city.isFavorite;
                        });
                      },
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
                      onPressed: () => _deleteCity(city),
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
        backgroundColor: Colors.purple.shade700,
        title: const Text("Favorites"),
      ),
      body: _cities.isEmpty
          ? const Center(
              child: Text(
                "No favorite cities",
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
            )
          : ListView.builder(
              itemCount: _cities.length,
              itemBuilder: (context, index) {
                final city = _cities[index];
                return _buildFancyCard(city);
              },
            ),
    );
  }
}
