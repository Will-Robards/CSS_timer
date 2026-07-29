import 'dart:io';
import 'package:csv/csv.dart';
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
  })  : _formatter = formatter,
        _calculateCSS = calculateCSS;

  /// Helper to map domain data into raw CSV string payload safely escaping formatting characters
  String _generateCsvString(List<SwimmerTestResult> results, int longDist, int shortDist) {
    final List<List<dynamic>> rows = [
      [
        'Swimmer',
        'Long Swim Lap Times',
        'Long Swim Finish Time',
        'Short Swim Lap Times',
        'Short Swim Finish Time',
        'CSS Time'
      ]
    ];

    for (final result in results) {
      final cssVal = _calculateCSS.execute(
        longTimeMs: result.finalTimeLong,
        shortTimeMs: result.finalTimeShort,
        longDistanceMeters: longDist,
        shortDistanceMeters: shortDist,
      );

      rows.add([
        result.swimmerName,
        result.lapTimesLong.map(_formatter.execute).join(' | '),
        _formatter.execute(result.finalTimeLong),
        result.lapTimesShort.map(_formatter.execute).join(' | '),
        _formatter.execute(result.finalTimeShort),
        _formatter.formatCss(cssVal),
      ]);
    }

    return const ListToCsvConverter().convert(rows);
  }

  @override
  Future<String> exportToDefaultDownloads({
    required List<SwimmerTestResult> results,
    required int longDistance,
    required int shortDistance,
  }) async {
    final csvContent = _generateCsvString(results, longDistance, shortDistance);
    
    Directory? downloadsDirectory;
    if (Platform.isAndroid) {
      downloadsDirectory = Directory('/storage/emulated/0/Download');
      if (!await downloadsDirectory.exists()) {
        downloadsDirectory = await getExternalStorageDirectory();
      }
    } else {
      // iOS / macOS application sandbox directory target containment
      downloadsDirectory = await getApplicationDocumentsDirectory();
    }

    final path = '${downloadsDirectory!.path}/swim_results_${DateTime.now().millisecondsSinceEpoch}.csv';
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
    // ✅ FIXED: Bypassed the obsolete '.platform' getter to use the direct-drive static method
    String? selectedDirectory = await FilePicker.getDirectoryPath();
    if (selectedDirectory == null) return null; // Operational guard: User aborted selection

    final csvContent = _generateCsvString(results, longDistance, shortDistance);
    final path = '$selectedDirectory/swim_results_${DateTime.now().millisecondsSinceEpoch}.csv';
    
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
    
    // Cache transiently to temporary directory so OS system can index attachment
    final tempDir = await getTemporaryDirectory();
    final tempPath = '${tempDir.path}/swim_results.csv';
    final tempFile = File(tempPath);
    await tempFile.writeAsString(csvContent);

    // Reverted to the Share.shareXFiles API compatible with share_plus v10.x
    // ignore: deprecated_member_use
    await Share.shareXFiles(
      [XFile(tempPath, mimeType: 'text/csv')],
      subject: 'Critical Swim Speed (CSS) Trial Results',
      text: 'Attached are the multi-swimmer trial results generated from the CSS Swim Timer.',
    );
  }
}