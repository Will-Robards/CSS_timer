class FormatDuration {
  const FormatDuration();

  /// Formats raw milliseconds safely into a clean 'MM:SS.t' racetrack profile string
  String execute(int milliseconds) {
    if (milliseconds < 0) return '00:00.0'; // 🚀 FIXED: Kept string size uniform
    
    final int minutes = milliseconds ~/ 60000;
    final int seconds = (milliseconds % 60000) ~/ 1000;
    
    // 🚀 FIXED: Added % 10 to ensure it is strictly a single digit (0-9)
    final int tenths = ((milliseconds % 1000) ~/ 100) % 10;

    final String minStr = minutes.toString().padLeft(2, '0');
    final String secStr = seconds.toString().padLeft(2, '0');
    final String tenStr = tenths.toString(); // Drops padLeft since it's always 1 digit

    return '$minStr:$secStr.$tenStr'; // 🎯 Uses the dot separator
  }

  /// Converts a nullable double of seconds-per-100m into a classic 'MM:SS.hh' swim time string
  String formatCss(double? paceInSeconds) {
    if (paceInSeconds == null || paceInSeconds <= 0) {
      return '00:00.00 /100m';
    }

    final int minutes = paceInSeconds ~/ 60;
    final double remainingSeconds = paceInSeconds % 60;
    final int seconds = remainingSeconds.toInt();
    
    // 🚀 FIXED: Added % 100 to catch any rounding calculations that could jump to 100
    final int hundredths = (((remainingSeconds - seconds) * 100).round()) % 100;

    final String minStr = minutes.toString().padLeft(2, '0');
    final String secStr = seconds.toString().padLeft(2, '0');
    final String hundStr = hundredths.toString().padLeft(2, '0');

    return '$minStr:$secStr.$hundStr /100m';
  }
}