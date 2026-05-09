import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiPage extends StatefulWidget {
  const ApiPage({super.key});

  @override
  State<ApiPage> createState() => _ApiPageState();
}

class _ApiPageState extends State<ApiPage> {
  String result = 'Press the button to fetch data';
  bool isLoading = false;

 
  Future<void> _fetchPost() async {
    setState(() {
      isLoading = true;
      result = 'Loading...';
    });

      final url = Uri.parse('https://api.restful-api.dev/objects?id=1');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data= jsonDecode(response.body);
        setState(() {
          result = 'Title: ${data[0]['id']}\n\nBody: ${data[0]['name']}';
          isLoading = false;
        });
        print('Success: ${data[0]['data']}');
      } else {
        setState(() {
          result = 'Request failed with status: ${response.statusCode}';
          isLoading = false;
        });
      }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Example'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
           
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                result,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
            ),
            SizedBox(height: 30),
            
           
            isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _fetchPost,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    ),
                    child: const Text(
                      'Fetch Post',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}