import 'package:flutter/material.dart';
import 'theme.dart';
import 'pages/home_page.dart';
import 'footer.dart' as footer;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AnimeApp());
}

class AnimeApp extends StatelessWidget {
  const AnimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Anime App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomePage(), // Ini dari pages/home_page.dart
    );
  }
}
