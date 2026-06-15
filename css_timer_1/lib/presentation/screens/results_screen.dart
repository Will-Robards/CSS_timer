import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../infrastructure/data_providers/user_data.dart'; 
import '../../domain/entities/swimmer_test_result.dart';
import '../../domain/usecases/calculate_css.dart';
import '../../domain/usecases/format_duration.dart';
import '../../data/contracts/result_exporter.dart';

class ResultsScreen extends StatefulWidget {
  final ResultExporter exporter;
  final CalculateCSS calculateCSS;
  final FormatDuration formatter;

  const ResultsScreen({
    super.key,
    required this.exporter,
    this.calculateCSS = const CalculateCSS(),
    this.formatter = const FormatDuration(),
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  String? _csvPath;
  bool _isExporting = false;

  /// Pure mapping function transforming legacy parallel lists into domain entities safely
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

  Future<void> _exportToDefault(List<SwimmerTestResult> results, int longDist, int shortDist) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      final path = await widget.exporter.exportToDefaultDownloads(
        results: results,
        longDistance: longDist,
        shortDistance: shortDist,
      );
      setState(() => _csvPath = path);
      _showFeedback('Saved to Downloads: $path');
    } catch (e) {
      _showFeedback('Failed to save to default location: $e');
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<void> _exportCustomLocation(List<SwimmerTestResult> results, int longDist, int shortDist) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      final path = await widget.exporter.exportToSelectedDirectory(
        results: results,
        longDistance: longDist,
        shortDistance: shortDist,
      );
      if (path != null) {
        setState(() => _csvPath = path);
        _showFeedback('Saved successfully to: $path');
      }
    } catch (e) {
      _showFeedback('Directory selection save error: $e');
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<void> _shareEmail(List<SwimmerTestResult> results, int longDist, int shortDist) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      await widget.exporter.shareViaEmail(
        results: results,
        longDistance: longDist,
        shortDistance: shortDist,
      );
    } catch (e) {
      _showFeedback('Unable to open share menu: $e');
    } finally {
      setState(() => _isExporting = false);
    }
  }

  void _showFeedback(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context);
    final results = _mapUserDataToEntities(userData);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Results Data Table'),
        actions: [
          IconButton(
            icon: _isExporting 
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.save_alt),
            tooltip: 'Save to Default Downloads',
            onPressed: () => _exportToDefault(results, userData.distanceToSwimLong, userData.distanceToSwimShort),
          ),
          IconButton(
            icon: _isExporting
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.folder_open),
            tooltip: 'Pick Custom Export Folder',
            onPressed: () => _exportCustomLocation(results, userData.distanceToSwimLong, userData.distanceToSwimShort),
          ),
          IconButton(
            icon: _isExporting
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.email_outlined),
            tooltip: 'Email/Share Results',
            onPressed: () => _shareEmail(results, userData.distanceToSwimLong, userData.distanceToSwimShort),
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
              'Select an action in the top bar to export or share results.',
              style: TextStyle(fontSize: 14),
            ),
    );
  }
}
