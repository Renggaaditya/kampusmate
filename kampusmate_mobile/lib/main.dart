import 'package:flutter/material.dart';

import 'pages/login_page.dart';

void main() {
  runApp(const KampusMateApp());
}

class KampusMateApp extends StatelessWidget {
  const KampusMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KampusMate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'SF Pro',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F6F61),
          brightness: Brightness.light,
        ),
      ),
      home: const LoginPage(),
    );
  }
}