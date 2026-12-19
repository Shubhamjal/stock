import 'package:flutter/material.dart';

import '../models/option_chain_model.dart';
import '../services/nse_api_service.dart';
import '../services/option_chain_parser.dart';
import '../widgets/option_chain_table.dart';

class OptionChainScreen extends StatefulWidget {
  const OptionChainScreen({super.key});

  @override
  State<OptionChainScreen> createState() => _OptionChainScreenState();
}

class _OptionChainScreenState extends State<OptionChainScreen> {
  final NseApiService _apiService = NseApiService();

  OptionChainModel? _optionChain;

  bool _isLoading = true;
  String? _error;

  String _selectedExpiry = '22-Dec-2026';
  List<String> _expiryDates = [];

  @override
  void initState() {
    super.initState();
    _loadOptionChain();
  }

  Future<void> _loadOptionChain({String? expiry}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      if (expiry != null) {
        _selectedExpiry = expiry;
      }

      // Fetch data from NSE.
      final response = await _apiService.fetchOptionChain(
        symbol: 'NIFTY',
        expiry: _selectedExpiry,
      );

      // Read available expiry dates.
      final records = response['records'];

      if (records is Map<String, dynamic>) {
        final rawExpiryDates = records['expiryDates'];

        if (rawExpiryDates is List) {
          _expiryDates = rawExpiryDates
              .map((date) => date.toString())
              .toList();
        }
      }

      // If selected expiry is unavailable, select the first available one.
      if (_expiryDates.isNotEmpty &&
          !_expiryDates.contains(_selectedExpiry)) {
        _selectedExpiry = _expiryDates.first;

        final updatedResponse = await _apiService.fetchOptionChain(
          symbol: 'NIFTY',
          expiry: _selectedExpiry,
        );

        final parsedData = OptionChainParser.parse(
          updatedResponse,
          expiry: _selectedExpiry,
        );

        if (!mounted) return;

        setState(() {
          _optionChain = parsedData;
          _isLoading = false;
        });

        return;
      }

      // Convert NSE JSON into our app model.
      final parsedData = OptionChainParser.parse(
        response,
        expiry: _selectedExpiry,
      );

      if (!mounted) return;

      setState(() {
        _optionChain = parsedData;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'NIFTY Option Chain',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : () => _loadOptionChain(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Market information
            _MarketHeader(
              spotPrice: _optionChain?.spotPrice,
              isLoading: _isLoading,
            ),

            const Divider(height: 1),

            // Expiry selector
            _ExpirySection(
              selectedExpiry: _selectedExpiry,
              expiryDates: _expiryDates,
              onChanged: (value) {
                if (value != null) {
                  _loadOptionChain(expiry: value);
                }
              },
            ),

            const Divider(height: 1),

            // Option chain
            const _SectionTitle(title: 'OPTION CHAIN'),

            SizedBox(
              height: 420,
              child: _buildOptionChainContent(),
            ),

            const Divider(height: 1),

            // Market analytics
            const _SectionTitle(title: 'MARKET ANALYSIS'),

            const SizedBox(height: 200),

            const Divider(height: 1),

            // Strike analytics
            const _SectionTitle(title: 'STRIKE ANALYSIS'),

            const SizedBox(height: 200),

            const Divider(height: 1),

            // Support and resistance
            const _SectionTitle(title: 'SUPPORT & RESISTANCE'),

            const SizedBox(height: 250),

            const Divider(height: 1),

            // OI graph
            const _SectionTitle(title: 'OI CHANGE ANALYSIS'),

            const SizedBox(height: 300),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionChainContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 35,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => _loadOptionChain(),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_optionChain == null || _optionChain!.entries.isEmpty) {
      return const Center(
        child: Text('No option-chain data available'),
      );
    }

    return OptionChainTable(
      optionChain: _optionChain!,
    );
  }
}

// MARKET HEADER

class _MarketHeader extends StatelessWidget {
  final double? spotPrice;
  final bool isLoading;

  const _MarketHeader({
    required this.spotPrice,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'NIFTY 50',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            spotPrice == null
                ? '--'
                : spotPrice!.toStringAsFixed(2),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            isLoading
                ? 'Connecting to NSE...'
                : 'Live NSE option-chain data',
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

// EXPIRY SECTION

class _ExpirySection extends StatelessWidget {
  final String selectedExpiry;
  final List<String> expiryDates;
  final ValueChanged<String?> onChanged;

  const _ExpirySection({
    required this.selectedExpiry,
    required this.expiryDates,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final dates = expiryDates.contains(selectedExpiry)
        ? expiryDates
        : [selectedExpiry, ...expiryDates];

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      child: Row(
        children: [
          const Text(
            'Expiry',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(width: 12),

          DropdownButton<String>(
            value: selectedExpiry,
            items: dates.map((date) {
              return DropdownMenuItem(
                value: date,
                child: Text(date),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// SECTION TITLE

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }
}