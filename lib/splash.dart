import 'dart:async';
import 'package:flutter/material.dart';
import './exp.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late String currentYear;

  @override
  void initState() {
    super.initState();
    currentYear = DateTime.now().year.toString();

    // Timer de 5 secondes pour aller à la page d'accueil
    Timer(const Duration(seconds: 5), () {
      goTox(context, const HomePage());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(), // pousse le logo vers le centre
            // Logo centré
            Center(
              child: Image.asset('assets/pp.png', width: 150, height: 150),
            ),
            const Spacer(), // espace flexible entre logo et texte
            // Texte copyright en bas
            Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: Text(
                "GTAP | LiviaTech Copyright $currentYear",
                style: const TextStyle(fontSize: 11),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
