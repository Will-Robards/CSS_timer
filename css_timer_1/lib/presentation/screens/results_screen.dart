import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:open_file/open_file.dart';

import '../../data/contracts/result_exporter.dart';
import '../../domain/entities/swimmer_test_result.dart';
import '../../domain/usecases/calculate_css.dart';
import '../../domain/usecases/format_duration.dart';
import '../../infrastructure/data_providers/user_data.dart';
import '../helpers/mock_swim_injector.dart';
import '../widgets/swimmer_result_card.dart';
import '../theme/app_colors.dart';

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
  List<SwimmerTestResult> _mapUserDataToEntities(UserData userData) {
    final activeSwimmers = userData.longSwimmers;

    return List.generate(activeSwimmers.length, (i) {
      final swimmer = activeSwimmers[i];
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
      if (mounted == true && path != null) {
        userData.setCsvPath(path);
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted == true) {
        userData.setExporting(false);
      }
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
      if (mounted == true) {
        userData.setExporting(false);
      }
    }
  }

  Future<void> _openFilePath(String filePath) async {
    try {
      // 1. Invoke the native OS file viewer via FileProvider content abstraction
      final result = await OpenFile.open(filePath);

      // 2. Inspect the result status code from the operating system
      if (result.type != ResultType.done) {
        // If no application (e.g., Excel/Sheets) is installed to view CSVs:
        await Clipboard.setData(ClipboardData(text: filePath));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not open file directly (${result.message}). Path copied to clipboard!'),
            ),
          );
        }
      }
    } catch (e) {
      // Defensive Fallback: Copy path to clipboard if hardware error occurs
      await Clipboard.setData(ClipboardData(text: filePath));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File path copied to clipboard.'),
          ),
        );
      }
    }
  }

  void _showError(String message) {
    if (mounted == false) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Action failed: $message')),
    );
  }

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
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                )
              ]
            : [
                // 1. Folder Selection Export
                IconButton(
                  icon: const Icon(Icons.create_new_folder_outlined),
                  tooltip: 'Save to Custom Folder',
                  onPressed: results.isEmpty
                      ? null
                      : () => _handleCustomDirectoryExport(userData),
                ),
                // 2. Direct Share / Email (Middle Download button purged!)
                IconButton(
                  icon: const Icon(Icons.share_outlined),
                  tooltip: 'Share via Email / Apps',
                  onPressed: results.isEmpty
                      ? null
                      : () => _handleShareViaEmail(userData),
                ),
              ],
      ),
      body: Column(
        children: [
          Expanded(
            child: results.isEmpty
                ? _buildEmptyStatePlaceholder(userData)
                : _buildTelemetryList(results, userData),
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

  Widget _buildEmptyStatePlaceholder(UserData userData) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.analytics_outlined,
                size: 64, color: AppColors.mutedLabel),
            const SizedBox(height: 16),
            const Text(
              'No timing metrics recorded yet.\nRun a stopwatch trial to populate logs.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.mutedLabel, fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => MockSwimInjector.injectFullRoster(userData),
              icon: const Icon(Icons.bolt, color: AppColors.textSelected),
              label: const Text('Auto-Populate Test Data'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coreAccentBlue,
                foregroundColor: AppColors.textSelected,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTelemetryList(
      List<SwimmerTestResult> results, UserData userData) {
    return ListView.builder(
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
    );
  }

  Widget _buildFooterStatus(UserData userData) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: userData.csvPath != null
          ? InkWell(
              onTap: () => _openFilePath(userData.csvPath!),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'CSV File Saved (Tap to Open / Copy Path):',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.mutedLabel,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userData.csvPath!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            )
          : const Text(
              'Select an action in the top bar to export or share results.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),
    );
  }
}