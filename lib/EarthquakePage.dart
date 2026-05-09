import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

class EarthquakePage extends StatefulWidget {
  const EarthquakePage({super.key});

  @override
  State<EarthquakePage> createState() => _EarthquakePageState();
}

class _EarthquakePageState extends State<EarthquakePage> {
  Future<List<Earthquake>> fetchEarthquakes() async {
    final url = Uri.parse(
        'https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_day.geojson');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      List features = data["features"]; // list of earthquakes
      return features.map((e) => Earthquake.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load earthquakes");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Earthquake Alerts")),
      body: FutureBuilder<List<Earthquake>>(
        future: fetchEarthquakes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final quakes = snapshot.data!;

          return ListView.builder(
            itemCount: quakes.length,
            itemBuilder: (context, index) {
              final quake = quakes[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        quake.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text("Magnitude: ${quake.mag}"),
                      Text("Location: ${quake.place}"),
                      Text("Depth: ${quake.depth} km"),
                      Text("Coordinates: ${quake.lat}, ${quake.long}"),

                      const SizedBox(height: 6),

                      Text(
                        "Time: ${DateTime.fromMillisecondsSinceEpoch(quake.time)}",
                        style: const TextStyle(fontSize: 13),
                      ),

                      const SizedBox(height: 10),

                      // Button to article
                      ElevatedButton(
                        onPressed: () async {
                          final Uri link = Uri.parse(quake.url);
                          if (await canLaunchUrl(link)) {
                            await launchUrl(link);
                          }
                        },
                        child: const Text("View Details"),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Model class
class Earthquake {
  final double mag;
  final String place;
  final String url;
  final int time;
  final double lat;
  final double long;
  final double depth;
  final String title;

  Earthquake({
    required this.mag,
    required this.place,
    required this.url,
    required this.time,
    required this.lat,
    required this.long,
    required this.depth,
    required this.title,
  });

  factory Earthquake.fromJson(Map<String, dynamic> json) {
    return Earthquake(
      mag: (json["properties"]["mag"] ?? 0).toDouble(),
      place: json["properties"]["place"] ?? "Unknown location",
      url: json["properties"]["url"],
      time: json["properties"]["time"],
      title: json["properties"]["title"] ?? "Earthquake",
      lat: json["geometry"]["coordinates"][1].toDouble(),
      long: json["geometry"]["coordinates"][0].toDouble(),
      depth: json["geometry"]["coordinates"][2].toDouble(),
    );
  }
}
