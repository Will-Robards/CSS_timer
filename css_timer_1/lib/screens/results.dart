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
      body: ListView.builder(
        itemCount: userData.swimmerNames.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(userData.swimmerNames[index]),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${userData.distanceToSwimLong}m: ${_formatTime(userData.finalTimesLong[index])}'),
                Text('${userData.numberOfLapsToSwimLong} Laps: ${_formatTime(userData.finalTimesLong[index])}'),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatTime(int milliseconds) {
    final minutes = (milliseconds ~/ 60000).toString().padLeft(2, '0');
    final seconds = ((milliseconds % 60000) ~/ 1000).toString().padLeft(2, '0');
    final millis = ((milliseconds % 1000) ~/ 10).toString().padLeft(2, '0');
    return '$minutes:$seconds:$millis';
  }
}
