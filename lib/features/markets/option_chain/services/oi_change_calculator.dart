import '../models/option_chain_model.dart';
import '../models/oi_change_model.dart';

class OiChangeCalculator {
  static OiChangeModel calculate(
      OptionChainModel optionChain,
      ) {
    final entries = optionChain.entries.map((entry) {
      return OiChangeEntry(
        strike: entry.strike,
        callChangeOi: entry.calls.changeOi,
        putChangeOi: entry.puts.changeOi,
      );
    }).toList();

    entries.sort(
          (a, b) => a.strike.compareTo(b.strike),
    );

    return OiChangeModel(
      entries: entries,
    );
  }
}