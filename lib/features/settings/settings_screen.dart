import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/connectivity_service.dart';
import '../../app/theme/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final connectivity = context.watch<ConnectivityService>();
    final themeProvider = context.watch<ThemeProvider>();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          // HEADER
          const Text(
            'Preferences',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Customize your MarketLab experience.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 25),

          // APPEARANCE
          _buildSectionTitle(context, 'Appearance'),

          const SizedBox(height: 10),

          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text(
                'App Theme',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Choose your preferred appearance'),

              trailing: DropdownButton<ThemeMode>(
                value: themeProvider.themeMode,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(
                    value: ThemeMode.system,
                    child: Text('System'),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.light,
                    child: Text('Light'),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.dark,
                    child: Text('Dark'),
                  ),
                ],
                onChanged: (mode) {
                  if (mode != null) {
                    themeProvider.setThemeMode(mode);
                  }
                },
              ),
            ),
          ),

          const SizedBox(height: 25),

          // NETWORK
          _buildSectionTitle(context, 'Connectivity'),

          const SizedBox(height: 10),

          Card(
            elevation: 0,
            child: ListTile(
              leading: Icon(
                connectivity.hasNetwork
                    ? Icons.wifi_rounded
                    : Icons.wifi_off_rounded,
                color: connectivity.hasNetwork
                    ? Colors.green
                    : Colors.red,
                size: 28,
              ),

              title: const Text(
                'Network Status',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              subtitle: Text(
                connectivity.hasNetwork
                    ? connectivity.connectionType
                    : 'No internet connection',
              ),

              trailing: IconButton(
                tooltip: 'Refresh connection',
                icon: const Icon(Icons.refresh),
                onPressed: connectivity.checkConnection,
              ),
            ),
          ),

          const SizedBox(height: 25),

          // ABOUT
          _buildSectionTitle(context, 'Information'),

          const SizedBox(height: 10),

          Card(
            elevation: 0,
            child: const ListTile(
              leading: Icon(Icons.info_outline_rounded),

              title: Text(
                'About MarketLab',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              subtitle: Text(
                'Personal Market Research Application',
              ),
            ),
          ),

          const SizedBox(height: 30),

          // FOOTER
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.show_chart_rounded,
                  size: 35,
                  color: Theme.of(context).colorScheme.primary,
                ),

                const SizedBox(height: 8),

                const Text(
                  'MarketLab',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Made for smarter market research',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}