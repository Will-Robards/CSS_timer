import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../contracts/result_exporter.dart';
import '../../domain/entities/swimmer_test_result.dart';
import '../../domain/usecases/format_duration.dart';
import '../../domain/usecases/calculate_css.dart';

class AdvancedCsvExporter implements ResultExporter {
  final FormatDuration _formatter;
  final CalculateCSS _calculateCSS;

  const AdvancedCsvExporter({
    FormatDuration formatter = const FormatDuration(),
    CalculateCSS calculateCSS = const CalculateCSS(),
  }) : _formatter = formatter,
       _calculateCSS = calculateCSS;

  /// Formats the current DateTime into standard YY_MM_DD_HH_MM_SS format
  String _generateTimestampFilename() {
    final now = DateTime.now();
    final yy = (now.year % 100).toString().padLeft(2, '0');
    final mm = now.month.toString().padLeft(2, '0');
    final dd = now.day.toString().padLeft(2, '0');
    final hh = now.hour.toString().padLeft(2, '0');
    final min = now.minute.toString().padLeft(2, '0');
    final ss = now.second.toString().padLeft(2, '0');

    return 'CSS swim results ${yy}_${mm}_${dd}_${hh}_${min}_$ss.csv';
  }

  /// Dynamically constructs tabular CSV data with explicit cumulative distance headers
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

    // Append Long Swim split headers (e.g., 50 / 400m, 100 / 400m)
    for (int i = 1; i <= maxLongSplits; i++) {
      final int distMark = (i * longSplitDist).round();
      headers.add('$distMark / ${longDist}m');
    }

    // Append Short Swim split headers (e.g., 50 / 200m, 100 / 200m)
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
          row.add(''); // Pad empty cells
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

  Future<String?> _downloadCsv(String csvContent, String filename) {
    return FilePicker.saveFile(
      fileName: filename,
      bytes: Uint8List.fromList(utf8.encode(csvContent)),
      type: FileType.custom,
      allowedExtensions: const ['csv'],
    );
  }

  @override
  Future<String?> exportToDefaultDownloads({
    required List<SwimmerTestResult> results,
    required int longDistance,
    required int shortDistance,
  }) async {
    final csvContent = _generateCsvString(results, longDistance, shortDistance);
    final filename = _generateTimestampFilename();
    if (kIsWeb) return _downloadCsv(csvContent, filename);

    Directory? downloadsDirectory;
    if (Platform.isAndroid) {
      downloadsDirectory = Directory('/storage/emulated/0/Download');
      if (!await downloadsDirectory.exists()) {
        downloadsDirectory = await getExternalStorageDirectory();
      }
    } else {
      downloadsDirectory = await getApplicationDocumentsDirectory();
    }

    final path = '${downloadsDirectory!.path}/$filename';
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
    final csvContent = _generateCsvString(results, longDistance, shortDistance);
    final filename = _generateTimestampFilename();
    if (kIsWeb) return _downloadCsv(csvContent, filename);

    String? selectedDirectory = await FilePicker.getDirectoryPath();
    if (selectedDirectory == null) return null;

    final path = '$selectedDirectory/$filename';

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
    final csvContent = _generateCsvString(results, longDistance, shortDistance);

    final filename = _generateTimestampFilename();
    if (kIsWeb) {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              Uint8List.fromList(utf8.encode(csvContent)),
              name: filename,
              mimeType: 'text/csv',
            ),
          ],
          subject: 'Critical Swim Speed (CSS) Trial Results',
          text:
              'Attached are the multi-swimmer trial results generated from the CSS Swim Timer.',
        ),
      );
      return;
    }

    final tempDir = await getTemporaryDirectory();
    final tempPath = '${tempDir.path}/$filename';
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
