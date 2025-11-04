import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_data.dart';
import '../widgets/play_button.dart';
import '../widgets/swimmer_name.dart';
import '../widgets/time_display.dart';
import '../widgets/distance_selector.dart';
import '../widgets/reset_button.dart';
import '../widgets/distance_swum.dart';
import '../widgets/number_of_laps_to_swim.dart';

class TimerShortScreen extends StatefulWidget {
  const TimerShortScreen({super.key});

  @override
  TimerShortScreenState createState() => TimerShortScreenState();
}

class TimerShortScreenState extends State<TimerShortScreen> {
  int _distanceToSwimShort = 100; // Default distance for short swim
  final List<GlobalKey<PlayButtonState>> _playButtonKeys = [];
  final List<bool> _highlighted = [];
  final List<int> _lapTimesShort = []; // Separate storage for short swim lap times
  final List<Color> _borderColors = [];
  final List<int> _distancesSwumShort = []; // Separate storage for short swim distances

  @override
  void initState() {
    super.initState();
    final userData = Provider.of<UserData>(context, listen: false);
    // Only set default if not changed by user
    if (userData.numberOfLapsToSwimShort == 2) {
      int lapsFor200 = max(2, ((200 / userData.poolLength).round() / 2).round() * 2); // Ensure even laps, minimum 2
      userData.updateNumberOfLapsToSwimShort(lapsFor200);
      userData.calculateDistanceToSwimShort(lapsFor200, userData.poolLength);
    }
    _distanceToSwimShort = userData.distanceToSwimShort;
    _playButtonKeys.addAll(List.generate(userData.swimmerNames.length, (index) => GlobalKey<PlayButtonState>()));
    _highlighted.addAll(List.generate(userData.swimmerNames.length, (index) => false));
    _lapTimesShort.addAll(List.generate(userData.swimmerNames.length, (index) => 0));
    _borderColors.addAll(List.generate(userData.swimmerNames.length, (index) => Colors.blue));
    _distancesSwumShort.addAll(List.generate(userData.swimmerNames.length, (index) => 0));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userData = Provider.of<UserData>(context, listen: false);
    setState(() {
      _distanceToSwimShort = userData.distanceToSwimShort; // Update distanceToSwimShort when returning to the screen
    });
  }

  void _handleLapPress(int index, int milliseconds) {
    setState(() {
      _highlighted[index] = true;
      _lapTimesShort[index] = milliseconds;
      _borderColors[index] = Colors.green;
      final int poolLength = Provider.of<UserData>(context, listen: false).poolLength;
      final userData = Provider.of<UserData>(context, listen: false);
      userData.saveLapTimeShort(index, milliseconds); // Save lap time for short swim
      userData.incrementDistanceSwumShort(index, poolLength * 2); // Use model to increment

      if (userData.distancesSwumShort[index] >= _distanceToSwimShort) {
        _playButtonKeys[index].currentState?.stopTimer();
        userData.stopTimerShort(index);
        _borderColors[index] = Colors.red;
      }
    });

    Future.delayed(const Duration(seconds: 3), () {
      final userData = Provider.of<UserData>(context, listen: false);
      setState(() {
        _highlighted[index] = false;
        if (userData.distancesSwumShort[index] < _distanceToSwimShort) {
          _borderColors[index] = Colors.blue;
        }
      });
    });
  }

  void updateDistanceToSwim(int distance) {
    setState(() {
      _distanceToSwimShort = distance; // Update local variable
    });
    final userData = Provider.of<UserData>(context, listen: false);
    userData.calculateDistanceToSwimShort(userData.numberOfLapsToSwimShort, userData.poolLength); // Recalculate short swim distance
  }

  void _resetTimer(int index) {
    _playButtonKeys[index].currentState?.stopTimer();
    _playButtonKeys[index].currentState?.resetButton();
    final userData = Provider.of<UserData>(context, listen: false);
    userData.resetTimerShort(index);
    userData.resetDistanceSwumShort(index); // Only reset on button press
    setState(() {
      _lapTimesShort[index] = 0;
      _borderColors[index] = Colors.blue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Short Swim'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6.0, bottom: 2.0),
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
                initialValue: userData.numberOfLapsToSwimShort, // Use short swim laps
                onChanged: (newValue) {
                  setState(() {
                    userData.updateNumberOfLapsToSwimShort(newValue); // Persist the value for short swim
                    _distanceToSwimShort = userData.distanceToSwimShort; // Ensure _distanceToSwimShort is updated
                  });
                },
              ),
            ],
          ),
          DistanceSelector(
            distanceToSwim: userData.distanceToSwimShort, // Use short swim property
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
                  final int time = userData.millisecondsListShort.removeAt(oldIndex);
                  userData.millisecondsListShort.insert(newIndex, time);
                  userData.reorderTimersShort(oldIndex, newIndex); // Reorder short swim timers
                  final GlobalKey<PlayButtonState> key = _playButtonKeys.removeAt(oldIndex);
                  _playButtonKeys.insert(newIndex, key);
                  final bool highlighted = _highlighted.removeAt(oldIndex);
                  _highlighted.insert(newIndex, highlighted);
                  final int lapTime = _lapTimesShort.removeAt(oldIndex);
                  _lapTimesShort.insert(newIndex, lapTime);
                  final Color borderColor = _borderColors.removeAt(oldIndex);
                  _borderColors.insert(newIndex, borderColor);
                  final int distanceSwum = _distancesSwumShort.removeAt(oldIndex);
                  _distancesSwumShort.insert(newIndex, distanceSwum);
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
                                isRunning: userData.isTimerRunningShort[index],
                                milliseconds: userData.millisecondsListShort[index],
                                onPressed: () {
                                  if (userData.distancesSwumShort[index] < _distanceToSwimShort) {
                                    userData.startTimerShort(index);
                                  }
                                },
                                onTimeUpdate: (milliseconds) {
                                  setState(() {
                                    if (!_highlighted[index]) {
                                      _lapTimesShort[index] = milliseconds;
                                    }
                                  });
                                },
                                onLapPressed: (milliseconds) => _handleLapPress(index, userData.millisecondsListShort[index]),
                                canStart: userData.distancesSwumShort[index] < _distanceToSwimShort,
                              ),
                            ),
                            const SizedBox(width: 8), // Small gap
                            Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                color: _highlighted[index] ? Colors.blue : Colors.transparent,
                                child: TimeDisplay(
                                  milliseconds: _highlighted[index] ? _lapTimesShort[index] : userData.millisecondsListShort[index],
                                  borderColor: _borderColors[index],
                                  borderWidth: 2.0,
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8), // Small gap
                            Align(
                              alignment: Alignment.centerRight,
                              child: DistanceSwum(distance: userData.distancesSwumShort[index]),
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
