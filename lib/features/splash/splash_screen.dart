import 'package:flutter/material.dart';

import '../../app/navigation/main_navigation.dart';

class SplashScreen extends StatefulWidget {

  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 2), () {

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const MainNavigationScreen(),
        ),
      );

    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Center(

        child: Column(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            const Icon(
              Icons.candlestick_chart,
              size: 75,
              color: Colors.deepPurple,
            ),

            const SizedBox(height: 15),

            const Text(
              'MarketLab',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Your Personal Market Terminal',
              style: TextStyle(
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),

            const SizedBox(height: 30),

            const CircularProgressIndicator(),

          ],
        ),
      ),
    );
  }
}