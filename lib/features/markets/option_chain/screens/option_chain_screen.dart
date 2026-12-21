
import 'dart:async';

import '../models/market_analytics_model.dart';
import '../services/market_analytics_calculator.dart';

import '../models/strike_analytics_model.dart';
import '../services/strike_analytics_calculator.dart';

import '../models/support_resistance_model.dart';
import '../services/support_resistance_calculator.dart';

import '../models/oi_change_model.dart';
import '../services/oi_change_calculator.dart';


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

  Timer? _refreshTimer;

  static const Duration _refreshInterval = Duration(seconds: 30);

  StrikeAnalyticsModel? _strikeAnalytics;

  SupportResistanceModel? _supportResistance;

  OiChangeModel? _oiChange;

  final NseApiService _apiService = NseApiService();

  OptionChainModel? _optionChain;

  MarketAnalyticsModel? _analytics;


  bool _isLoading = true;
  String? _error;

  String _selectedSymbol = 'NIFTY';
  String _selectedExpiry = '22-Dec-2026';

  List<String> _expiryDates = [];

  final List<String> _availableSymbols = [
    'NIFTY',
    'SENSEX',
  ];

  @override
  void initState() {
    super.initState();

    _loadOptionChain();

    _refreshTimer = Timer.periodic(
      _refreshInterval,
          (timer) {
        if (mounted && !_isLoading) {
          _loadOptionChain();
        }
      },
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadOptionChain({
    String? expiry,
    String? symbol,
  }) async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    if (symbol != null && symbol != _selectedSymbol) {
      _selectedSymbol = symbol;
      _selectedExpiry = '';
      _expiryDates = [];
      _optionChain = null;
    }

    if (expiry != null) {
      _selectedExpiry = expiry;
    }

    try {
      // Fetch NSE option-chain data.
      var response = await _apiService.fetchOptionChain(
        symbol: _selectedSymbol,
        expiry: _selectedExpiry.isEmpty
            ? '22-Dec-2026'
            : _selectedExpiry,
      );

      // Extract available expiry dates.
      final records = response['records'];

      if (records is Map<String, dynamic>) {
        final rawExpiryDates = records['expiryDates'];

        if (rawExpiryDates is List) {
          _expiryDates = rawExpiryDates
              .map((date) => date.toString())
              .toList();
        }
      }

      // Select a valid expiry if necessary.
      if (_expiryDates.isNotEmpty &&
          !_expiryDates.contains(_selectedExpiry)) {
        _selectedExpiry = _expiryDates.first;

        response = await _apiService.fetchOptionChain(
          symbol: _selectedSymbol,
          expiry: _selectedExpiry,
        );
      }

      // Parse NSE response.
      final parsedData = OptionChainParser.parse(
        response,
        expiry: _selectedExpiry,
      );

      final oiChange =
      OiChangeCalculator.calculate(parsedData);

      final supportResistance =
      SupportResistanceCalculator.calculate(parsedData);

      final strikeAnalytics =
      StrikeAnalyticsCalculator.calculate(parsedData);

      final analytics =
      MarketAnalyticsCalculator.calculate(parsedData);

      if (!mounted) return;

      setState(() {
        _optionChain = parsedData;
        _analytics = analytics;
        _strikeAnalytics=strikeAnalytics;
        _supportResistance = supportResistance;
        _oiChange = oiChange;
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
        title: Text(
          '$_selectedSymbol Option Chain',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _isLoading
                ? null
                : () => _loadOptionChain(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Index selector
            _IndexSelector(
              selectedSymbol: _selectedSymbol,
              availableSymbols: _availableSymbols,
              onChanged: (value) {
                if (value != null && value != _selectedSymbol) {
                  _loadOptionChain(symbol: value);
                }
              },
            ),

            const Divider(height: 1),

            // Market information
            _MarketHeader(
              symbol: _selectedSymbol,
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

            if (_analytics != null)
              _MarketAnalyticsSection(analytics: _analytics!)
            else
              const SizedBox(
                height: 200,
                child: Center(
                  child: Text('Analytics unavailable'),
                ),
              ),

            const Divider(height: 1),

            // Strike analytics
            const _SectionTitle(title: 'STRIKE ANALYSIS'),

            if (_strikeAnalytics != null)
              _StrikeAnalyticsSection(
                analytics: _strikeAnalytics!,
              )
            else
              const SizedBox(
                height: 100,
                child: Center(
                  child: Text('Strike analytics unavailable'),
                ),
              ),

            const Divider(height: 1),

            // Support and resistance
            const _SectionTitle(title: 'SUPPORT & RESISTANCE'),

            if (_supportResistance != null)
              _SupportResistanceSection(
                data: _supportResistance!,
              )
            else
              const SizedBox(
                height: 100,
                child: Center(
                  child: Text('Support & resistance unavailable'),
                ),
              ),

            const Divider(height: 1),

            // OI graph
            const _SectionTitle(title: 'OPEN INTEREST CHANGE'),

            if (_oiChange != null)
              _OiChangeSection(data: _oiChange!)
            else
              const SizedBox(
                height: 100,
                child: Center(
                  child: Text('OI change data unavailable'),
                ),
              ),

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

class _OiChangeSection extends StatelessWidget {
  final OiChangeModel data;

  const _OiChangeSection({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    if (data.entries.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No OI change data available'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CALL CHANGE OI',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            ...data.entries.map(
                  (entry) => _OiChangeRow(
                strike: entry.strike,
                value: entry.callChangeOi,
              ),
            ),

            const Divider(height: 30),

            const Text(
              'PUT CHANGE OI',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            ...data.entries.map(
                  (entry) => _OiChangeRow(
                strike: entry.strike,
                value: entry.putChangeOi,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OiChangeRow extends StatelessWidget {
  final int strike;
  final int value;

  const _OiChangeRow({
    required this.strike,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = value >= 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 65,
            child: Text('$strike'),
          ),
          Expanded(
            child: Text(
              value.toString(),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isPositive
                    ? Colors.green
                    : Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportResistanceSection extends StatelessWidget {
  final SupportResistanceModel data;

  const _SupportResistanceSection({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'RESISTANCE',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            _buildLevels(data.resistances, 'R'),

            const Divider(height: 30),

            const Text(
              'SUPPORT',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            _buildLevels(data.supports, 'S'),
          ],
        ),
      ),
    );
  }

  Widget _buildLevels(List<PriceLevel> levels, String prefix) {
    if (levels.isEmpty) {
      return const Text('No levels available');
    }

    return Column(
      children: List.generate(levels.length, (index) {
        final level = levels[index];

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$prefix${index + 1}'),
              Text(
                level.strike.toString(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('OI: ${level.oi}'),
            ],
          ),
        );
      }),
    );
  }
}
class _StrikeAnalyticsSection extends StatelessWidget {
  final StrikeAnalyticsModel analytics;

  const _StrikeAnalyticsSection({
    required this.analytics,
  });

  String formatStrike(int value) {
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _row(
              'Maximum Call OI',
              formatStrike(analytics.maxCallOiStrike),
            ),
            _row(
              'Maximum Put OI',
              formatStrike(analytics.maxPutOiStrike),
            ),
            const Divider(),
            _row(
              'Maximum Call Change OI',
              formatStrike(analytics.maxCallChangeOiStrike),
            ),
            _row(
              'Maximum Put Change OI',
              formatStrike(analytics.maxPutChangeOiStrike),
            ),
            const Divider(),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Strike-wise PCR',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            ...analytics.strikePcrData.map(
                  (item) => _row(
                '${item.strike}',
                item.pcr.toStringAsFixed(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// MARKET ANALYTICS SECTION

class _MarketAnalyticsSection extends StatelessWidget {
  final MarketAnalyticsModel analytics;

  const _MarketAnalyticsSection({
    required this.analytics,
  });

  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ',',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _AnalyticsRow(
            title: 'Total Call OI',
            value: _formatNumber(analytics.totalCallOi),
            color: Colors.red,
          ),

          _AnalyticsRow(
            title: 'Total Put OI',
            value: _formatNumber(analytics.totalPutOi),
            color: Colors.green,
          ),

          const Divider(),

          _AnalyticsRow(
            title: 'Call Change OI',
            value: _formatNumber(analytics.totalCallChangeOi),
            color: Colors.red,
          ),

          _AnalyticsRow(
            title: 'Put Change OI',
            value: _formatNumber(analytics.totalPutChangeOi),
            color: Colors.green,
          ),

          const Divider(),

          _AnalyticsRow(
            title: 'Call Volume',
            value: _formatNumber(analytics.totalCallVolume),
          ),

          _AnalyticsRow(
            title: 'Put Volume',
            value: _formatNumber(analytics.totalPutVolume),
          ),

          const Divider(),

          _AnalyticsRow(
            title: 'Put Call Ratio (PCR)',
            value: analytics.pcr.toStringAsFixed(2),
            isBold: true,
          ),
        ],
      ),
    );
  }
}

// ANALYTICS ROW

class _AnalyticsRow extends StatelessWidget {
  final String title;
  final String value;
  final Color? color;
  final bool isBold;

  const _AnalyticsRow({
    required this.title,
    required this.value,
    this.color,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
// INDEX SELECTOR

class _IndexSelector extends StatelessWidget {
  final String selectedSymbol;
  final List<String> availableSymbols;
  final ValueChanged<String?> onChanged;

  const _IndexSelector({
    required this.selectedSymbol,
    required this.availableSymbols,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      child: Row(
        children: [
          const Text(
            'Index',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 16),
          DropdownButton<String>(
            value: selectedSymbol,
            items: availableSymbols.map((symbol) {
              return DropdownMenuItem<String>(
                value: symbol,
                child: Text(symbol),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// MARKET HEADER

class _MarketHeader extends StatelessWidget {
  final String symbol;
  final double? spotPrice;
  final bool isLoading;

  const _MarketHeader({
    required this.symbol,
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
          Text(
            symbol == 'NIFTY' ? 'NIFTY 50' : 'SENSEX',
            style: const TextStyle(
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
                : 'NSE option-chain data',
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
        : [
      if (selectedExpiry.isNotEmpty) selectedExpiry,
      ...expiryDates,
    ];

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
            value: selectedExpiry.isEmpty ? null : selectedExpiry,
            hint: const Text('Select expiry'),
            items: dates.map((date) {
              return DropdownMenuItem<String>(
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