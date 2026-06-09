class FormatDuration {
  const FormatDuration();

  String execute(int milliseconds) {
    final minutes = (milliseconds ~/ 60000).toString().padLeft(2, '0');
    final seconds = ((milliseconds % 60000) ~/ 1000).toString().padLeft(2, '0');
    final millis = ((milliseconds % 1000) ~/ 10).toString().padLeft(2, '0');
    return '$minutes:$seconds:$millis';
  }

  String formatCss(double? secondsPer100m) {
    if (secondsPer100m == null) return 'N/A';
    final minutes = secondsPer100m ~/ 60;
    final seconds = (secondsPer100m % 60).round().toString().padLeft(2, '0');
    return '$minutes:$seconds /100m';
  }
}
