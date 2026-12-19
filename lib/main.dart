import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'app/theme/theme_provider.dart';
import 'core/network/connectivity_service.dart';
import 'core/network/network_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Theme
  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();

  // Connectivity
  final connectivityService = ConnectivityService();
  await connectivityService.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(
          value: themeProvider,
        ),

        ChangeNotifierProvider.value(
          value: connectivityService,
        ),

        Provider<NetworkService>(
          create: (_) => NetworkService(),
          dispose: (_, service) => service.dispose(),
        ),
      ],
      child: const MarketLabApp(),
    ),
  );
}