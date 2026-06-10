class FormatDuration {
  const FormatDuration();

  /// Formats raw milliseconds safely into a clean 'MM:SS:mm' racetrack profile string
  String execute(int milliseconds) {
    if (milliseconds < 0) return '00:00:00';
    
    final int minutes = milliseconds ~/ 60000;
    final int seconds = (milliseconds % 60000) ~/ 1000;
    final int hundredths = (milliseconds % 1000) ~/ 10;

    final String minStr = minutes.toString().padLeft(2, '0');
    final String secStr = seconds.toString().padLeft(2, '0');
    final String hundStr = hundredths.toString().padLeft(2, '0');

    return '$minStr:$secStr:$hundStr';
  }

  /// Converts a nullable double of seconds-per-100m into a classic 'MM:SS.hh' swim time string
  /// Automatically catches null or zero bounds safely without crashing the UI thread.
  String formatCss(double? paceInSeconds) {
    // Centralised Null & Boundary Safety Guard
    if (paceInSeconds == null || paceInSeconds <= 0) {
      return '00:00.00 /100m';
    }

    final int minutes = paceInSeconds ~/ 60;
    final double remainingSeconds = paceInSeconds % 60;
    final int seconds = remainingSeconds.toInt();
    final int hundredths = ((remainingSeconds - seconds) * 100).round();

    final String minStr = minutes.toString().padLeft(2, '0');
    final String secStr = seconds.toString().padLeft(2, '0');
    final String hundStr = hundredths.toString().padLeft(2, '0');

    return '$minStr:$secStr.$hundStr /100m';
  }
}