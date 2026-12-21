import '../models/option_chain_model.dart';
import '../models/support_resistance_model.dart';

class SupportResistanceCalculator {
  static SupportResistanceModel calculate(
      OptionChainModel optionChain,
      ) {
    final spotPrice = optionChain.spotPrice;

    // Resistance: Call OI above spot price.
    final resistanceEntries = optionChain.entries
        .where((entry) => entry.strike > spotPrice)
        .toList();

    resistanceEntries.sort(
          (a, b) => b.calls.oi.compareTo(a.calls.oi),
    );

    // Support: Put OI below spot price.
    final supportEntries = optionChain.entries
        .where((entry) => entry.strike < spotPrice)
        .toList();

    supportEntries.sort(
          (a, b) => b.puts.oi.compareTo(a.puts.oi),
    );

    final supports = supportEntries
        .where((entry) => entry.puts.oi > 0)
        .take(3)
        .map(
          (entry) => PriceLevel(
        strike: entry.strike,
        oi: entry.puts.oi,
      ),
    )
        .toList();

    final resistances = resistanceEntries
        .where((entry) => entry.calls.oi > 0)
        .take(3)
        .map(
          (entry) => PriceLevel(
        strike: entry.strike,
        oi: entry.calls.oi,
      ),
    )
        .toList();

    return SupportResistanceModel(
      supports: supports,
      resistances: resistances,
    );
  }
}