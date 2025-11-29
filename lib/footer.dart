import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Anime Apps'),
        centerTitle: true,
      ),
      body: Center(
        child: Text(
          'Selamat datang di Anime Apps!',
          style: TextStyle(fontSize: 24),
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.grey.shade200,
        padding: const EdgeInsets.all(12),
        child: const Text(
          'Nama Ku: Fahry Aditya Setiawan  |  Anime Apps',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Colors.black54),
        ),
      ),
    );
  }
}

void main() => runApp(const MaterialApp(home: HomePage()));
