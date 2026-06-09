class SwimmerTestResult {
  final String swimmerName;
  final List<int> lapTimesLong;
  final int finalTimeLong;
  final List<int> lapTimesShort;
  final int finalTimeShort;

  const SwimmerTestResult({
    required this.swimmerName,
    required this.lapTimesLong,
    required this.finalTimeLong,
    required this.lapTimesShort,
    required this.finalTimeShort,
  });
}
