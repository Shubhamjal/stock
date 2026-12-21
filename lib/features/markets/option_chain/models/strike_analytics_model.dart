class StrikeAnalyticsModel {
  final int maxCallOiStrike;
  final int maxPutOiStrike;

  final int maxCallChangeOiStrike;
  final int maxPutChangeOiStrike;

  final List<StrikePcrData> strikePcrData;

  const StrikeAnalyticsModel({
    required this.maxCallOiStrike,
    required this.maxPutOiStrike,
    required this.maxCallChangeOiStrike,
    required this.maxPutChangeOiStrike,
    required this.strikePcrData,
  });
}

class StrikePcrData {
  final int strike;
  final int callOi;
  final int putOi;
  final double pcr;

  const StrikePcrData({
    required this.strike,
    required this.callOi,
    required this.putOi,
    required this.pcr,
  });
}