
import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';

void main() {
  runApp(const KriyaBorneoApp());
}

class KriyaBorneoApp extends StatelessWidget {
  const KriyaBorneoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kriya Borneo',

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF174B2A),
          primary: const Color(0xFF174B2A),
          secondary: const Color(0xFFC5A34A),
          surface: const Color(0xFFFFFEFA),
        ),

        scaffoldBackgroundColor: const Color(0xFFFFFEFA),

        useMaterial3: true,
      ),

      home: const SplashScreen(),
    );
  }
}
