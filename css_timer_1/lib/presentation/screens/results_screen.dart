import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../infrastructure/data_providers/user_data.dart'; 
import '../../domain/entities/swimmer_test_result.dart';
import '../../domain/usecases/calculate_css.dart';
import '../../domain/usecases/format_duration.dart';
import '../../data/contracts/result_exporter.dart';
import '../widgets/swimmer_result_card.dart';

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

  // ✅ FIXED: The mounting bracket is restored. The static chassis now correctly spawns its dynamic engine room.
  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

// The Active Engine Room: This manages the data mappings and coordinates the cross-boundary export pipelines.
class _ResultsScreenState extends State<ResultsScreen> {

  List<SwimmerTestResult> _mapUserDataToEntities(UserData userData) {
    // ✅ FIXED: Drive the generator using active, filtered swimmers instead of the raw names list!
    final activeSwimmers = userData.longSwimmers;

    return List.generate(activeSwimmers.length, (i) {
      final swimmer = activeSwimmers[i];
      // Extract the stable internal identity index from our domain entity
      final int originalLaneIndex = swimmer.index;

      return SwimmerTestResult(
        swimmerName: swimmer.name,
        lapTimesLong: swimmer.lapTimes,
        finalTimeLong: userData.isTimerRunningLong[originalLaneIndex] 
            ? userData.millisecondsList[originalLaneIndex] 
            : userData.finalTimesLong[originalLaneIndex],
        lapTimesShort: userData.shortSwimmers.length > i 
            ? userData.shortSwimmers[i].lapTimes 
            : const [],
        finalTimeShort: userData.isTimerRunningShort[originalLaneIndex] 
            ? userData.millisecondsListShort[originalLaneIndex] 
            : userData.finalTimesShort[originalLaneIndex],
        poolLength: userData.poolLength,
      );
    });
  }

  Future<void> _handleDefaultExport(UserData userData) async {
    final results = _mapUserDataToEntities(userData);
    if (results.isEmpty) return;

    userData.setExporting(true);
    userData.setCsvPath(null);

    try {
      final path = await widget.exporter.exportToDefaultDownloads(
        results: results,
        longDistance: userData.distanceToSwimLong,
        shortDistance: userData.distanceToSwimShort,
      );
      if (mounted) userData.setCsvPath(path);
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) userData.setExporting(false);
    }
  }

  Future<void> _handleCustomDirectoryExport(UserData userData) async {
    final results = _mapUserDataToEntities(userData);
    if (results.isEmpty) return;

    userData.setExporting(true);
    userData.setCsvPath(null);

    try {
      final path = await widget.exporter.exportToSelectedDirectory(
        results: results,
        longDistance: userData.distanceToSwimLong,
        shortDistance: userData.distanceToSwimShort,
      );
      if (mounted && path != null) userData.setCsvPath(path);
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) userData.setExporting(false);
    }
  }

  Future<void> _handleShareViaEmail(UserData userData) async {
    final results = _mapUserDataToEntities(userData);
    if (results.isEmpty) return;

    userData.setExporting(true);
    try {
      await widget.exporter.shareViaEmail(
        results: results,
        longDistance: userData.distanceToSwimLong,
        shortDistance: userData.distanceToSwimShort,
      );
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) userData.setExporting(false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Action failed: $message')),
    );
  }

  // ✅ FIXED: The build method is now correctly situated inside the active State class layer.
  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context, listen: true);
    final results = _mapUserDataToEntities(userData);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CSS Test Results'),
        centerTitle: true,
        actions: userData.isExporting
            ? [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.0, color: Colors.blue),
                    ),
                  ),
                )
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.create_new_folder_outlined),
                  tooltip: 'Save to Custom Folder',
                  onPressed: results.isEmpty ? null : () => _handleCustomDirectoryExport(userData),
                ),
                IconButton(
                  icon: const Icon(Icons.file_download_outlined),
                  tooltip: 'Export to Downloads',
                  onPressed: results.isEmpty ? null : () => _handleDefaultExport(userData),
                ),
                IconButton(
                  icon: const Icon(Icons.share_outlined),
                  tooltip: 'Share via Email / Apps',
                  onPressed: results.isEmpty ? null : () => _handleShareViaEmail(userData),
                ),
              ],
      ),
      body: Column(
        children: [
          Expanded(
            child: results.isEmpty
                ? const Center(
                    child: Text(
                      'No timing metrics recorded yet.\nRun a stopwatch trial to populate logs.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      return SwimmerResultCard(
                        result: results[index],
                        calculateCSS: widget.calculateCSS,
                        formatter: widget.formatter,
                        distanceLong: userData.distanceToSwimLong,
                        distanceShort: userData.distanceToSwimShort,
                        unit: userData.selectedUnit ?? 'meters',
                        poolLength: userData.poolLength,
                      );
                    },
                  ),
          ),
          Container(
            width: double.infinity,
            color: Theme.of(context).scaffoldBackgroundColor,
            child: _buildFooterStatus(userData),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterStatus(UserData userData) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: userData.csvPath != null
          ? SelectableText(
              'CSV file saved at:\n${userData.csvPath}',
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