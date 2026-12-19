import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'theme/theme_provider.dart';

import '../features/splash/splash_screen.dart';

class MarketLabApp extends StatelessWidget {

  const MarketLabApp({super.key});

  @override
  Widget build(BuildContext context) {

    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(

      debugShowCheckedModeBanner: false,

      title: 'MarketLab',

      theme: AppTheme.lightTheme,

      darkTheme: AppTheme.darkTheme,

      themeMode: themeProvider.themeMode,

      home: const SplashScreen(),

    );
  }
}