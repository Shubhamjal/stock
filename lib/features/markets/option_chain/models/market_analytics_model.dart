class MarketAnalyticsModel {
  final int totalCallOi;
  final int totalPutOi;

  final int totalCallChangeOi;
  final int totalPutChangeOi;

  final int totalCallVolume;
  final int totalPutVolume;

  final double pcr;

  const MarketAnalyticsModel({
    required this.totalCallOi,
    required this.totalPutOi,
    required this.totalCallChangeOi,
    required this.totalPutChangeOi,
    required this.totalCallVolume,
    required this.totalPutVolume,
    required this.pcr,
  });
}