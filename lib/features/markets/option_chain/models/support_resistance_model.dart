class SupportResistanceModel {
  final List<PriceLevel> supports;
  final List<PriceLevel> resistances;

  const SupportResistanceModel({
    required this.supports,
    required this.resistances,
  });
}

class PriceLevel {
  final int strike;
  final int oi;

  const PriceLevel({
    required this.strike,
    required this.oi,
  });
}