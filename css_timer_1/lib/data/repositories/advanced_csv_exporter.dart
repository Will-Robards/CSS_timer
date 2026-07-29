import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../contracts/result_exporter.dart';
import '../../domain/entities/swimmer_test_result.dart';
import '../../domain/usecases/format_duration.dart';
import '../../domain/usecases/calculate_css.dart';

/// Concrete adapter implementing the [ResultExporter] boundary contract.
/// Translates domain entities into formatted CSV telemetry spreadsheets.
class AdvancedCsvExporter implements ResultExporter {
  final FormatDuration _formatter;
  final CalculateCSS _calculateCSS;

  const AdvancedCsvExporter({
    FormatDuration formatter = const FormatDuration(),
    CalculateCSS calculateCSS = const CalculateCSS(),
  })  : _formatter = formatter,
        _calculateCSS = calculateCSS;

  /// Dynamically constructs tabular CSV data with explicit cumulative distance headers
  /// e.g., "50 / 400m", "100 / 400m", etc.
  String _generateCsvString(
    List<SwimmerTestResult> results,
    int longDist,
    int shortDist,
  ) {
    if (results.isEmpty) {
      return 'Name,CSS Pace\n';
    }

    // 1. Determine maximum split counts across all swimmer datasets
    int maxLongSplits = 0;
    int maxShortSplits = 0;

    for (final r in results) {
      if (r.lapTimesLong.length > maxLongSplits) {
        maxLongSplits = r.lapTimesLong.length;
      }
      if (r.lapTimesShort.length > maxShortSplits) {
        maxShortSplits = r.lapTimesShort.length;
      }
    }

    // 2. Calculate distance per split length (e.g., 400m / 8 splits = 50m per split)
    final double longSplitDist =
        maxLongSplits > 0 ? longDist / maxLongSplits : 0;
    final double shortSplitDist =
        maxShortSplits > 0 ? shortDist / maxShortSplits : 0;

    // 3. Build Dynamic Header Row
    final List<dynamic> headers = ['Name', 'CSS Pace'];

    // Append Long Swim split headers formatted as "Lap Distance / Total Distance" (e.g., 50 / 400m)
    for (int i = 1; i <= maxLongSplits; i++) {
      final int distMark = (i * longSplitDist).round();
      headers.add('$distMark / ${longDist}m');
    }

    // Append Short Swim split headers formatted as "Lap Distance / Total Distance" (e.g., 50 / 200m)
    for (int i = 1; i <= maxShortSplits; i++) {
      final int distMark = (i * shortSplitDist).round();
      headers.add('$distMark / ${shortDist}m');
    }

    final List<List<dynamic>> rows = [headers];

    // 4. Populate Data Rows
    for (final result in results) {
      final cssVal = _calculateCSS.execute(
        longTimeMs: result.finalTimeLong,
        shortTimeMs: result.finalTimeShort,
        longDistanceMeters: longDist,
        shortDistanceMeters: shortDist,
      );

      final List<dynamic> row = [
        result.swimmerName,
        _formatter.formatCss(cssVal),
      ];

      // Populate Long Swim Cumulative Lap Splits
      for (int i = 0; i < maxLongSplits; i++) {
        if (i < result.lapTimesLong.length) {
          row.add(_formatter.execute(result.lapTimesLong[i]));
        } else {
          row.add(''); // Pad empty cells if swimmer has fewer splits
        }
      }

      // Populate Short Swim Cumulative Lap Splits
      for (int i = 0; i < maxShortSplits; i++) {
        if (i < result.lapTimesShort.length) {
          row.add(_formatter.execute(result.lapTimesShort[i]));
        } else {
          row.add(''); // Pad empty cells
        }
      }

      rows.add(row);
    }

    return const ListToCsvConverter().convert(rows);
  }

  @override
  Future<String> exportToDefaultDownloads({
    required List<SwimmerTestResult> results,
    required int longDistance,
    required int shortDistance,
  }) async {
    final csvContent =
        _generateCsvString(results, longDistance, shortDistance);

    Directory? downloadsDirectory;
    if (Platform.isAndroid) {
      downloadsDirectory = Directory('/storage/emulated/0/Download');
      if (!await downloadsDirectory.exists()) {
        downloadsDirectory = await getExternalStorageDirectory();
      }
    } else {
      downloadsDirectory = await getApplicationDocumentsDirectory();
    }

    final path =
        '${downloadsDirectory!.path}/swim_results_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File(path);
    await file.writeAsString(csvContent);
    return path;
  }

  @override
  Future<String?> exportToSelectedDirectory({
    required List<SwimmerTestResult> results,
    required int longDistance,
    required int shortDistance,
  }) async {
    String? selectedDirectory = await FilePicker.getDirectoryPath();
    if (selectedDirectory == null) return null;

    final csvContent =
        _generateCsvString(results, longDistance, shortDistance);
    final path =
        '$selectedDirectory/swim_results_${DateTime.now().millisecondsSinceEpoch}.csv';

    final file = File(path);
    await file.writeAsString(csvContent);
    return path;
  }

  @override
  Future<void> shareViaEmail({
    required List<SwimmerTestResult> results,
    required int longDistance,
    required int shortDistance,
  }) async {
    final csvContent =
        _generateCsvString(results, longDistance, shortDistance);

    final tempDir = await getTemporaryDirectory();
    final tempPath = '${tempDir.path}/swim_results.csv';
    final tempFile = File(tempPath);
    await tempFile.writeAsString(csvContent);

    // ignore: deprecated_member_use
    await Share.shareXFiles(
      [XFile(tempPath, mimeType: 'text/csv')],
      subject: 'Critical Swim Speed (CSS) Trial Results',
      text:
          'Attached are the multi-swimmer trial results generated from the CSS Swim Timer.',
    );
  }
}