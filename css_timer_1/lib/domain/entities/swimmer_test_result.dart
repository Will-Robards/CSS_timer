class SwimmerTestResult {
  final String swimmerName;
  final List<int> lapTimesLong;
  final int finalTimeLong;
  final List<int> lapTimesShort;
  final int finalTimeShort;
  final int poolLength; // 🚀 ADDED: Keeps the pool geometry bound to the results envelope

  const SwimmerTestResult({
    required this.swimmerName,
    required this.lapTimesLong,
    required this.finalTimeLong,
    required this.lapTimesShort,
    required this.finalTimeShort,
    required this.poolLength,
  });
}