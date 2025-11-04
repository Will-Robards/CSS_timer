import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_data.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  String? _csvPath;

  Future<void> exportResults(BuildContext context, UserData userData) async {
    List<List<dynamic>> rows = [
      [
        'Swimmer',
        'Long Swim Lap Times',
        'Long Swim Finish Time',
        'Short Swim Lap Times',
        'Short Swim Finish Time',
        'CSS Time'
      ]
    ];

    for (int i = 0; i < userData.swimmerNames.length; i++) {
      rows.add([
        userData.swimmerNames[i],
        userData.lapTimesLong[i].map(_formatTime).join(' | '),
        _formatTime(userData.finalTimesLong[i]),
        userData.lapTimesShort[i].map(_formatTime).join(' | '),
        _formatTime(userData.millisecondsListShort[i]),
        _calculateCSS(
          userData.finalTimesLong[i],
          userData.millisecondsListShort[i],
          userData.distanceToSwimLong,
          userData.distanceToSwimShort,
        ),
      ]);
    }

    String csvData = const ListToCsvConverter().convert(rows);
    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/swim_results.csv';
    final file = File(path);
    await file.writeAsString(csvData);

    setState(() {
      _csvPath = path;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Results exported to $path')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => exportResults(context, userData),
          ),
        ],
        // Remove the leading arrow to allow swipe navigation
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back),
        //   onPressed: () {
        //     Navigator.of(context).maybePop();
        //   },
        // ),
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
                rows: List<DataRow>.generate(
                  userData.swimmerNames.length,
                  (index) => DataRow(
                    cells: [
                      DataCell(Text(userData.swimmerNames[index])),
                      DataCell(Text(_formatTime(
                        userData.isTimerRunningLong[index]
                            ? userData.millisecondsList[index]
                            : userData.finalTimesLong[index]
                      ))),
                      DataCell(Text(_formatTime(
                        userData.isTimerRunningShort[index]
                            ? userData.millisecondsListShort[index]
                            : userData.millisecondsListShort[index]
                      ))),
                      DataCell(Text(_calculateCSS(
                        userData.finalTimesLong[index],
                        userData.millisecondsListShort[index],
                        userData.distanceToSwimLong,
                        userData.distanceToSwimShort,
                      ))),
                      DataCell(
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: userData.lapTimesLong[index]
                                .map((ms) => Text(
                                      _formatTime(ms),
                                      style: const TextStyle(fontSize: 10, height: 1.1),
                                    ))
                                .toList(),
                          ),
                        ),
                      ),
                      DataCell(
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: userData.lapTimesShort[index]
                                .map((ms) => Text(
                                      _formatTime(ms),
                                      style: const TextStyle(fontSize: 10, height: 1.1),
                                    ))
                                .toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_csvPath != null)
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: SelectableText(
                'CSV file saved at:\n$_csvPath',
                style: const TextStyle(
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                  fontSize: 14,
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                'Press the download icon to export results as CSV.',
                style: const TextStyle(fontSize: 14),
              ),
            ),
        ],
      ),
    );
  }

  String _formatTime(int milliseconds) {
    final minutes = (milliseconds ~/ 60000).toString().padLeft(2, '0');
    final seconds = ((milliseconds % 60000) ~/ 1000).toString().padLeft(2, '0');
    final millis = ((milliseconds % 1000) ~/ 10).toString().padLeft(2, '0');
    return '$minutes:$seconds:$millis';
  }

  String _calculateCSS(int longTime, int shortTime, int longDistance, int shortDistance) {
    if (longTime == 0 || shortTime == 0 || longDistance == 0 || shortDistance == 0) {
      return 'N/A';
    }
    final distanceDiff = longDistance - shortDistance;
    if (distanceDiff == 0) return 'N/A';
    final cssSecondsPerMeter = (longTime - shortTime) / 1000 / distanceDiff;
    final cssSecondsPer100m = cssSecondsPerMeter * 100;
    final minutes = cssSecondsPer100m ~/ 60;
    final seconds = (cssSecondsPer100m % 60).round().toString().padLeft(2, '0');
    return '$minutes:$seconds /100m';
  }
}
