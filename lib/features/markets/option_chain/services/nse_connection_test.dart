
import 'nse_api_service.dart';
import 'option_chain_parser.dart';

Future<void> main() async {
  final service = NseApiService();

  try {
    print('Fetching NIFTY option chain...');

// 1. Fetch actual NSE response
    final response = await service.fetchOptionChain(
      symbol: 'NIFTY',
      expiry: '22-Dec-2026',
    );

    print('NSE response received.');

// 2. Parse NSE JSON into our Dart model
    final optionChain = OptionChainParser.parse(
      response,
      expiry: '22-Dec-2026',
    );

// 3. Display parsed results
    print('\n========== MARKETLAB DATA ==========');

    print('Symbol: NIFTY');
    print('Expiry: ${optionChain.expiry}');
    print('Spot Price: ${optionChain.spotPrice}');
    print('Total Strikes: ${optionChain.entries.length}');
    print('ATM Strike: ${optionChain.atmStrike}');

// 4. Display first strike
    if (optionChain.entries.isNotEmpty) {
      final entry = optionChain.entries.first;

      print('\n========== FIRST STRIKE ==========');
      print('Strike: ${entry.strike}');

      print('\nCALL DATA');
      print('OI: ${entry.calls.oi}');
      print('Change OI: ${entry.calls.changeOi}');
      print('Volume: ${entry.calls.volume}');
      print('IV: ${entry.calls.iv}');
      print('LTP: ${entry.calls.ltp}');
      print('Change: ${entry.calls.change}');

      print('\nPUT DATA');
      print('OI: ${entry.puts.oi}');
      print('Change OI: ${entry.puts.changeOi}');
      print('Volume: ${entry.puts.volume}');
      print('IV: ${entry.puts.iv}');
      print('LTP: ${entry.puts.ltp}');
      print('Change: ${entry.puts.change}');
    }

    print('\n========== TEST SUCCESSFUL ==========');
  } catch (e, stackTrace) {
    print('TEST FAILED: $e');
    print(stackTrace);
  }
}
