
import '../models/option_chain_model.dart';

class OptionChainParser {
  static OptionChainModel parse(
      Map<String, dynamic> json, {
        required String expiry,
      }) {
    final records = json['records'];

    if (records is! Map<String, dynamic>) {
      throw Exception('Invalid NSE records format');
    }

    final rawEntries = records['data'];

    if (rawEntries is! List) {
      throw Exception('NSE option-chain data not found');
    }

    final spotPrice = _toDouble(records['underlyingValue']);

    final entries = <OptionChainEntry>[];

    for (final item in rawEntries) {
      if (item is! Map<String, dynamic>) continue;

      final strike = _toInt(item['strikePrice']);

      final calls = _parseContract(item['CE']);
      final puts = _parseContract(item['PE']);

      entries.add(
        OptionChainEntry(
          strike: strike,
          calls: calls,
          puts: puts,
        ),
      );
    }

    entries.sort((a, b) => a.strike.compareTo(b.strike));

    return OptionChainModel(
      spotPrice: spotPrice,
      expiry: expiry,
      entries: entries,
    );
  }

  static OptionContractData _parseContract(dynamic data) {
    if (data is! Map<String, dynamic>) {
      return _emptyContract();
    }

    return OptionContractData(
      oi: _toInt(data['openInterest']),
      changeOi: _toInt(data['changeinOpenInterest']),
      volume: _toInt(data['totalTradedVolume']),
      iv: _toDouble(data['impliedVolatility']),
      ltp: _toDouble(data['lastPrice']),
      change: _toDouble(data['change']),
      bidQty: _toInt(data['buyQuantity1']),
      bid: _toDouble(data['buyPrice1']),
      ask: _toDouble(data['sellPrice1']),
      askQty: _toInt(data['sellQuantity1']),
    );
  }

  static OptionContractData _emptyContract() {
    return const OptionContractData(
      oi: 0,
      changeOi: 0,
      volume: 0,
      iv: 0,
      ltp: 0,
      change: 0,
      bidQty: 0,
      bid: 0,
      ask: 0,
      askQty: 0,
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;

    if (value is num) return value.toInt();

    return int.tryParse(value.toString()) ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;

    if (value is num) return value.toDouble();

    return double.tryParse(value.toString()) ?? 0;
  }
}
