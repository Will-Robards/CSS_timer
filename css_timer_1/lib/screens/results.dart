import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_data.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            const DataColumn(label: Text('Swimmer')),
            DataColumn(label: Text('${userData.distanceToSwimLong}m Time')), // Long swim distance
            DataColumn(label: Text('${userData.distanceToSwimShort}m Time')), // Short swim distance
            const DataColumn(label: Text('CSS Time')),
          ],
          rows: List<DataRow>.generate(
            userData.swimmerNames.length,
            (index) => DataRow(
              cells: [
                DataCell(Text(userData.swimmerNames[index])), // Swimmer name
                DataCell(Text(_formatTime(userData.finalTimesLong[index]))), // Long swim time
                DataCell(Text(_formatTime(userData.millisecondsListShort[index]))), // Short swim time
                DataCell(Text(_calculateCSS(
                  userData.finalTimesLong[index],
                  userData.millisecondsListShort[index],
                  userData.distanceToSwimLong,
                  userData.distanceToSwimShort,
                ))), // CSS time
              ],
            ),
          ),
        ),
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
    final css = (longTime - shortTime) / (longDistance - shortDistance) * 100;
    return '${css.toStringAsFixed(2)} s/100';
  }
}
