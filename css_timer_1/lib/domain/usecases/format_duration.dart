class FormatDuration {
  const FormatDuration();

  String execute(int durationMs, {bool showMilliseconds = true}) {
    final int hundredths = (durationMs ~/ 100) % 10;
    final int totalSeconds = durationMs ~/ 1000;
    final int seconds = totalSeconds % 60;
    final int minutes = totalSeconds ~/ 60;

    final String minutesStr = minutes.toString().padLeft(2, '0');
    final String secondsStr = seconds.toString().padLeft(2, '0');

    if (showMilliseconds) {
      return '$minutesStr:$secondsStr.$hundredths';
    } else {
      return '$minutesStr:$secondsStr';
    }
  }

  // Retain existing formatters (e.g., CSS formatters) below intact
  String formatCss(double secondsVal) {
    if (secondsVal <= 0 || secondsVal.isInfinite || secondsVal.isNaN) {
      return '00:00.00';
    }
    final int totalHundredths = (secondsVal * 100).round();
    final int minutes = totalHundredths ~/ 6000;
    final int seconds = (totalHundredths % 6000) ~/ 100;
    final int hundredths = totalHundredths % 100;

    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}.${hundredths.toString().padLeft(2, '0')}';
  }
}