class OptionChainModel {
  final double spotPrice;
  final String expiry;
  final List<OptionChainEntry> entries;

  const OptionChainModel({
    required this.spotPrice,
    required this.expiry,
    required this.entries,
  });

  // Automatically calculate ATM strike.
  int get atmStrike {
    if (entries.isEmpty) return 0;

    return entries
        .map((entry) => entry.strike)
        .reduce((a, b) {
      final distanceA = (a - spotPrice).abs();
      final distanceB = (b - spotPrice).abs();

      return distanceA <= distanceB ? a : b;
    });
  }
}

// Individual strike row.
class OptionChainEntry {
  final int strike;
  final OptionContractData calls;
  final OptionContractData puts;

  const OptionChainEntry({
    required this.strike,
    required this.calls,
    required this.puts,
  });
}

// Common data structure for CE and PE contracts.
class OptionContractData {
  final int oi;
  final int changeOi;
  final int volume;

  final double iv;
  final double ltp;
  final double change;

  final int bidQty;
  final double bid;

  final double ask;
  final int askQty;

  const OptionContractData({
    required this.oi,
    required this.changeOi,
    required this.volume,
    required this.iv,
    required this.ltp,
    required this.change,
    required this.bidQty,
    required this.bid,
    required this.ask,
    required this.askQty,
  });
}