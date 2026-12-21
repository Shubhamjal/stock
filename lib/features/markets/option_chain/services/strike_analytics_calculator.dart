import '../models/option_chain_model.dart';
import '../models/strike_analytics_model.dart';

class StrikeAnalyticsCalculator {
  static StrikeAnalyticsModel calculate(
      OptionChainModel optionChain,
      ) {
    if (optionChain.entries.isEmpty) {
      throw Exception('Option chain is empty');
    }

    final entries = optionChain.entries;

    // Maximum Call OI
    final maxCallOiEntry = entries.reduce(
          (a, b) => a.calls.oi >= b.calls.oi ? a : b,
    );

    // Maximum Put OI
    final maxPutOiEntry = entries.reduce(
          (a, b) => a.puts.oi >= b.puts.oi ? a : b,
    );

    // Maximum positive Call Change OI
    final maxCallChangeEntry = entries.reduce(
          (a, b) =>
      a.calls.changeOi >= b.calls.changeOi ? a : b,
    );

    // Maximum positive Put Change OI
    final maxPutChangeEntry = entries.reduce(
          (a, b) =>
      a.puts.changeOi >= b.puts.changeOi ? a : b,
    );

    // Strike-wise PCR
    final strikePcrData = entries.map((entry) {
      final callOi = entry.calls.oi;
      final putOi = entry.puts.oi;

      final pcr = callOi == 0 ? 0.0 : putOi / callOi;

      return StrikePcrData(
        strike: entry.strike,
        callOi: callOi,
        putOi: putOi,
        pcr: pcr,
      );
    }).toList();

    return StrikeAnalyticsModel(
      maxCallOiStrike: maxCallOiEntry.strike,
      maxPutOiStrike: maxPutOiEntry.strike,
      maxCallChangeOiStrike: maxCallChangeEntry.strike,
      maxPutChangeOiStrike: maxPutChangeEntry.strike,
      strikePcrData: strikePcrData,
    );
  }
}