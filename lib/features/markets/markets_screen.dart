import 'package:flutter/material.dart';

import 'option_chain/screens/option_chain_screen.dart';

class MarketsScreen extends StatelessWidget {
  const MarketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.candlestick_chart,
                size: 32,
              ),

              title: const Text(
                'NIFTY Option Chain',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              subtitle: const Text(
                'View Call and Put options',
              ),

              trailing: const Icon(Icons.arrow_forward_ios),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                    const OptionChainScreen(),
                  ),
                );
              },
            ),
          ),

        ],
      ),
    );
  }
}