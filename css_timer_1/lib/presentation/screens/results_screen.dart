
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_data.dart'; // Keep until entirely refactored out
import '../../domain/entities/swimmer_test_result.dart';
import '../../domain/usecases/calculate_css.dart';
import '../../domain/usecases/format_duration.dart';
import '../../data/repositories/csv_result_exporter.dart';
import '../../data/contracts/result_exporter.dart';

class ResultsScreen extends StatefulWidget {
  final ResultExporter exporter;
  final CalculateCSS calculateCSS;
  final FormatDuration formatter;

  const ResultsScreen({
    super.key,
    this.exporter = const CsvResultExporter(),
    this.calculateCSS = const CalculateCSS(),
    this.formatter = const FormatDuration(),
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  String? _csvPath;
  bool _isExporting = false;

  List<SwimmerTestResult> _mapUserDataToEntities(UserData userData) {
    return List.generate(userData.swimmerNames.length, (i) {
      return SwimmerTestResult(
        swimmerName: userData.swimmerNames[i],
        lapTimesLong: userData.lapTimesLong[i],
        finalTimeLong: userData.isTimerRunningLong[i] 
            ? userData.millisecondsList[i] 
            : userData.finalTimesLong[i],
        lapTimesShort: userData.lapTimesShort[i],
        finalTimeShort: userData.millisecondsListShort[i],
      );
    });
  }

  Future<void> _handleExport(List<SwimmerTestResult> results, int longDist, int shortDist) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      final path = await widget.exporter.export(
        results: results,
        longDistance: longDist,
        shortDistance: shortDist,
      );
      setState(() => _csvPath = path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Results exported to $path')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context);
    final results = _mapUserDataToEntities(userData);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
        actions: [
          IconButton(
            icon: _isExporting 
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.download),
            onPressed: () => _handleExport(results, userData.distanceToSwimLong, userData.distanceToSwimShort),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  const DataColumn(label: Text('Swimmer')),
                  DataColumn(label: Text('${userData.distanceToSwimLong}m Time')),
                  DataColumn(label: Text('${userData.distanceToSwimShort}m Time')),
                  const DataColumn(label: Text('CSS Time')),
                  const DataColumn(label: Text('Long Lap Times')),
                  const DataColumn(label: Text('Short Lap Times')),
                ],
                rows: results.map((result) => _buildDataRow(result, userData)).toList(),
              ),
            ),
          ),
          _buildFooterStatus(),
        ],
      ),
    );
  }

  DataRow _buildDataRow(SwimmerTestResult result, UserData userData) {
    final cssVal = widget.calculateCSS.execute(
      longTimeMs: result.finalTimeLong,
      shortTimeMs: result.finalTimeShort,
      longDistanceMeters: userData.distanceToSwimLong,
      shortDistanceMeters: userData.distanceToSwimShort,
    );

    return DataRow(
      cells: [
        DataCell(Text(result.swimmerName)),
        DataCell(Text(widget.formatter.execute(result.finalTimeLong))),
        DataCell(Text(widget.formatter.execute(result.finalTimeShort))),
        DataCell(Text(widget.formatter.formatCss(cssVal))),
        DataCell(_buildLapTimesColumn(result.lapTimesLong)),
        DataCell(_buildLapTimesColumn(result.lapTimesShort)),
      ],
    );
  }

  Widget _buildLapTimesColumn(List<int> lapTimes) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: lapTimes.map((ms) => Text(
          widget.formatter.execute(ms),
          style: const TextStyle(fontSize: 10, height: 1.1),
        )).toList(),
      ),
    );
  }

  Widget _buildFooterStatus() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: _csvPath != null
          ? SelectableText(
              'CSV file saved at:\n$_csvPath',
              style: const TextStyle(
                color: Colors.blue,
                decoration: TextDecoration.underline,
                fontSize: 14,
              ),
            )
          : const Text(
              'Press the download icon to export results as CSV.',
              style: TextStyle(fontSize: 14),
            ),
    );
  }
}
