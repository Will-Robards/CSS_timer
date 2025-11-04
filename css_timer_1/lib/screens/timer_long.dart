import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../models/user_data.dart';
import '../widgets/play_button.dart';
import '../widgets/swimmer_name.dart';
import '../widgets/time_display.dart';
import '../widgets/distance_selector.dart';
import '../widgets/reset_button.dart';
import '../widgets/distance_swum.dart';
import '../widgets/number_of_laps_to_swim.dart'; // Update this import

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  TimerScreenState createState() => TimerScreenState();
}

class TimerScreenState extends State<TimerScreen> {
  int _distanceToSwimLong = 200; // Change variable name
  final List<GlobalKey<PlayButtonState>> _playButtonKeys = [];
  final List<bool> _highlighted = [];
  final List<int> _lapTimesLong = []; // Rename from _lapTimes
  final List<Color> _borderColors = [];
  final List<int> _distancesSwumLong = []; // Rename from _distancesSwum

  @override
  void initState() {
    super.initState();
    final userData = Provider.of<UserData>(context, listen: false);
    // Only set default if not changed by user
    if (userData.numberOfLapsToSwimLong == 2) {
      int lapsFor400 = max(2, ((400 / userData.poolLength).round() / 2).round() * 2);
      userData.updateNumberOfLapsToSwimLong(lapsFor400);
      userData.calculateDistanceToSwim(lapsFor400, userData.poolLength);
    }
    _distanceToSwimLong = userData.distanceToSwimLong;
    _playButtonKeys.addAll(List.generate(userData.swimmerNames.length, (index) => GlobalKey<PlayButtonState>()));
    _highlighted.addAll(List.generate(userData.swimmerNames.length, (index) => false));
    _lapTimesLong.addAll(List.generate(userData.swimmerNames.length, (index) => 0));
    _borderColors.addAll(List.generate(userData.swimmerNames.length, (index) => Colors.blue));
    _distancesSwumLong.addAll(List.generate(userData.swimmerNames.length, (index) => 0));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userData = Provider.of<UserData>(context, listen: false);
    setState(() {
      _distanceToSwimLong = userData.distanceToSwimLong; // Update distanceToSwim when returning to the screen
    });
  }

  void _handleLapPress(int index, int milliseconds) {
    setState(() {
      _highlighted[index] = true;
      _lapTimesLong[index] = milliseconds;
      _borderColors[index] = Colors.green;
      final int poolLength = Provider.of<UserData>(context, listen: false).poolLength;
      _distancesSwumLong[index] += poolLength * 2; // Use distancesSwumLong

      final userData = Provider.of<UserData>(context, listen: false);
      userData.saveLapTimeLong(index, milliseconds); // Use saveLapTimeLong for long swim lap times
      userData.incrementDistanceSwumLong(index, poolLength * 2); // Use model to increment

      if (userData.distancesSwumLong[index] >= _distanceToSwimLong) {
        _playButtonKeys[index].currentState?.stopTimer();
        userData.stopTimer(index);
        _borderColors[index] = Colors.red;
      }
    });

    Future.delayed(const Duration(seconds: 3), () {
      final userData = Provider.of<UserData>(context, listen: false);
      setState(() {
        _highlighted[index] = false;
        if (userData.distancesSwumLong[index] < _distanceToSwimLong) {
          _borderColors[index] = Colors.blue;
        }
      });
    });
  }

  void updateDistanceToSwim(int distance) {
    setState(() {
      _distanceToSwimLong = distance;
    });
    final userData = Provider.of<UserData>(context, listen: false);
    userData.calculateDistanceToSwim(distance, userData.poolLength); // Update to use distanceToSwimLong
  }

  void _resetTimer(int index) {
    _playButtonKeys[index].currentState?.stopTimer();
    _playButtonKeys[index].currentState?.resetButton();
    final userData = Provider.of<UserData>(context, listen: false);
    userData.resetTimer(index);
    userData.resetDistanceSwumLong(index); // Only reset on button press
    setState(() {
      _lapTimesLong[index] = 0;
      _borderColors[index] = Colors.blue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Long Swim'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6.0, bottom: 4.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Pool Length: ${Provider.of<UserData>(context).poolLength} ${Provider.of<UserData>(context).selectedUnit ?? 'm'}',
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Number of Laps to Swim: '), // Add label
              NumberOfLapsToSwim(
                initialValue: userData.numberOfLapsToSwimLong, // Update to use numberOfLapsToSwimLong
                onChanged: (newValue) {
                  setState(() {
                    userData.updateNumberOfLapsToSwimLong(newValue); // Update to use numberOfLapsToSwimLong
                    _distanceToSwimLong = userData.poolLength * newValue;
                    userData.calculateDistanceToSwim(newValue, userData.poolLength);
                  });
                },
              ),
            ],
          ),
          DistanceSelector(
            distanceToSwim: userData.distanceToSwimLong, // Update to use distanceToSwimLong
            onDistanceSelected: updateDistanceToSwim,
          ),
          Expanded(
            child: ReorderableListView(
              onReorder: (int oldIndex, int newIndex) {
                setState(() {
                  if (newIndex > oldIndex) {
                    newIndex -= 1;
                  }
                  final String item = userData.swimmerNames.removeAt(oldIndex);
                  userData.swimmerNames.insert(newIndex, item);
                  final int time = userData.millisecondsList.removeAt(oldIndex);
                  userData.millisecondsList.insert(newIndex, time);
                  userData.reorderTimers(oldIndex, newIndex);
                  final GlobalKey<PlayButtonState> key = _playButtonKeys.removeAt(oldIndex);
                  _playButtonKeys.insert(newIndex, key);
                  final bool highlighted = _highlighted.removeAt(oldIndex);
                  _highlighted.insert(newIndex, highlighted);
                  final int lapTime = _lapTimesLong.removeAt(oldIndex);
                  _lapTimesLong.insert(newIndex, lapTime);
                  final Color borderColor = _borderColors.removeAt(oldIndex);
                  _borderColors.insert(newIndex, borderColor);
                  final int distanceSwum = _distancesSwumLong.removeAt(oldIndex);
                  _distancesSwumLong.insert(newIndex, distanceSwum);
                });
              },
              children: <Widget>[
                for (int index = 0; index < userData.swimmerNames.length; index++)
                  ListTile(
                    key: ValueKey(userData.swimmerNames[index]),
                    title: Row(
                      children: [
                        Flexible(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: SwimmerName(name: userData.swimmerNames[index]),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: PlayButton(
                                key: _playButtonKeys[index],
                                isRunning: userData.isTimerRunningLong[index],
                                milliseconds: userData.millisecondsList[index],
                                onPressed: () {
                                  if (userData.distancesSwumLong[index] < _distanceToSwimLong) {
                                    userData.startTimer(index);
                                  }
                                },
                                onTimeUpdate: (milliseconds) {
                                  setState(() {
                                    if (!_highlighted[index]) {
                                      _lapTimesLong[index] = milliseconds;
                                    }
                                  });
                                },
                                onLapPressed: (milliseconds) => _handleLapPress(index, userData.millisecondsList[index]),
                                canStart: userData.distancesSwumLong[index] < _distanceToSwimLong,
                              ),
                            ),
                            const SizedBox(width: 8), // Small gap
                            Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                color: _highlighted[index] ? Colors.blue : Colors.transparent,
                                child: TimeDisplay(
                                  milliseconds: _highlighted[index] ? _lapTimesLong[index] : userData.millisecondsList[index],
                                  borderColor: _borderColors[index],
                                  borderWidth: 2.0,
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8), // Small gap
                            Align(
                              alignment: Alignment.centerRight,
                              child: DistanceSwum(distance: userData.distancesSwumLong[index]),
                            ),
                            const SizedBox(width: 8), // Small gap
                            Align(
                              alignment: Alignment.centerRight,
                              child: ResetButton(onPressed: () => _resetTimer(index)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
