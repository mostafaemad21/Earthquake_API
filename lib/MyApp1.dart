import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MyApp1 extends StatelessWidget {
  const MyApp1({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: PostScreen());
  }
}

// Simple model for one post
class Post {
  final String id;
  final String name;
  final String color;
  final String capacity;

  Post({
    required this.id,
    required this.name,
    required this.color,
    required this.capacity,
  });

  // Create Post from JSON
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      name: json['name'],
      color: json['data']['color'] ,
      capacity: json['data']['capacity'] ,

    );
  }
}

// Function to get post from API
Future<Post> fetchPost() async {
  final url = Uri.parse('https://api.restful-api.dev/objects?id=1');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    final List data = jsonDecode(response.body);
    return Post.fromJson(data[0]);
  } else {
    throw Exception('Failed to load post');
  }
}

class PostScreen extends StatelessWidget {
  const PostScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Single Post Example')),
      body: Center(
        child: FutureBuilder<Post>(
          future: fetchPost(),
          builder: (context, snapshot) {
            // 1) Loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }
            // 2) Error
            if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            }
            // 3) Data ready
            if (snapshot.hasData) {
              final post = snapshot.data!;
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Name: ${post.name}'),
                    Text('ID: ${post.id}'),
                    Text(
                      'Color: ${post.color}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                     Text(
                      'Capacity: ${post.capacity}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }
            // Fallback
            return const Text('No data');
          },
        ),
      ),
    );
  }
}
