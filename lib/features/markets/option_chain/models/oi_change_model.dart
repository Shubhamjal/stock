class OiChangeModel {
  final List<OiChangeEntry> entries;

  const OiChangeModel({
    required this.entries,
  });
}

class OiChangeEntry {
  final int strike;
  final int callChangeOi;
  final int putChangeOi;

  const OiChangeEntry({
    required this.strike,
    required this.callChangeOi,
    required this.putChangeOi,
  });
}