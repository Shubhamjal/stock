import '../models/option_chain_model.dart';
import '../models/market_analytics_model.dart';

class MarketAnalyticsCalculator {
  static MarketAnalyticsModel calculate(OptionChainModel optionChain) {
    int totalCallOi = 0;
    int totalPutOi = 0;

    int totalCallChangeOi = 0;
    int totalPutChangeOi = 0;

    int totalCallVolume = 0;
    int totalPutVolume = 0;

    for (final entry in optionChain.entries) {
      // Call statistics
      totalCallOi += entry.calls.oi;
      totalCallChangeOi += entry.calls.changeOi;
      totalCallVolume += entry.calls.volume;

      // Put statistics
      totalPutOi += entry.puts.oi;
      totalPutChangeOi += entry.puts.changeOi;
      totalPutVolume += entry.puts.volume;
    }

    // Put-Call Ratio
    final double pcr = totalCallOi == 0
        ? 0
        : totalPutOi / totalCallOi;

    return MarketAnalyticsModel(
      totalCallOi: totalCallOi,
      totalPutOi: totalPutOi,
      totalCallChangeOi: totalCallChangeOi,
      totalPutChangeOi: totalPutChangeOi,
      totalCallVolume: totalCallVolume,
      totalPutVolume: totalPutVolume,
      pcr: pcr,
    );
  }
}