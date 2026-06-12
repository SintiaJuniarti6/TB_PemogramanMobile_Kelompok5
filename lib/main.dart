import 'package:flutter/material.dart';
import 'pages/splash_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chibit',
      home: Scaffold(
        backgroundColor: const Color(0xFF8A6D6D), // background luar

        body: Center(
          child: Container(
            width: 393, // ukuran iPhone 16 / Figma kamu
            height: 852,
            decoration: BoxDecoration(
              color: const Color(0xFFF8ECEC),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 10,
                  color: Colors.black12,
                ),
              ],
            ),

            child: const SplashPage(),
          ),
        ),
      ),
    );
  }
}