import 'package:flutter/material.dart';

import 'pages/login_page.dart';
import 'pages/map_page.dart';
import 'pages/profile_page.dart';

void main() {
  runApp(const GenckatApp());
}

class GenckatApp extends StatelessWidget {
  const GenckatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GENÇKAT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/map': (context) => const MapPage(),
        '/profile': (context) => const ProfilePage(),
      },
    );
  }
}
