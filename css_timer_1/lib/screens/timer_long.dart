import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
  int _distanceToSwim = 200; // Change variable name
  final List<GlobalKey<PlayButtonState>> _playButtonKeys = [];
  final List<bool> _highlighted = [];
  final List<int> _lapTimes = [];
  final List<Color> _borderColors = [];
  final List<int> _distancesSwum = [];

  @override
  void initState() {
    super.initState();
    final userData = Provider.of<UserData>(context, listen: false);
    _playButtonKeys.addAll(List.generate(userData.swimmerNames.length, (index) => GlobalKey<PlayButtonState>()));
    _highlighted.addAll(List.generate(userData.swimmerNames.length, (index) => false));
    _lapTimes.addAll(List.generate(userData.swimmerNames.length, (index) => 0));
    _borderColors.addAll(List.generate(userData.swimmerNames.length, (index) => Colors.blue));
    _distancesSwum.addAll(List.generate(userData.swimmerNames.length, (index) => 0));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userData = Provider.of<UserData>(context, listen: false);
    setState(() {
      _distanceToSwim = userData.distanceToSwim; // Update distanceToSwim when returning to the screen
    });
  }

  void _handleLapPress(int index, int milliseconds) {
    setState(() {
      _highlighted[index] = true;
      _lapTimes[index] = milliseconds;
      _borderColors[index] = Colors.green;
      final int poolLength = Provider.of<UserData>(context, listen: false).selectedLength;
      _distancesSwum[index] += poolLength * 2; // Increment by poolLength * 2

      final userData = Provider.of<UserData>(context, listen: false);
      userData.saveLapTime(index, milliseconds);

      if (_distancesSwum[index] >= _distanceToSwim) { // Change variable name
        _playButtonKeys[index].currentState?.stopTimer();
        userData.stopTimer(index);
        _borderColors[index] = Colors.red;
      }
    });

    Future.delayed(const Duration(seconds: 3), () {
      setState(() {
        _highlighted[index] = false;
        if (_distancesSwum[index] < _distanceToSwim) { // Change variable name
          _borderColors[index] = Colors.blue;
        }
      });
    });
  }

  void _selectDistance(int distance) {
    setState(() {
      _distanceToSwim = distance; // Change variable name
    });
    final userData = Provider.of<UserData>(context, listen: false);
    userData.calculateDistanceToSwim(distance, userData.selectedLength);
  }

  void _resetTimer(int index) {
    _playButtonKeys[index].currentState?.stopTimer();
    _playButtonKeys[index].currentState?.resetButton();
    final userData = Provider.of<UserData>(context, listen: false);
    userData.resetTimer(index);
    setState(() {
      _distancesSwum[index] = 0;
      _lapTimes[index] = 0; // Reset lap time
      _borderColors[index] = Colors.blue; // Reset border color to blue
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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Number of Laps to Swim: '), // Add label
              NumberOfLapsToSwim(
                initialValue: userData.numberOfLapsToSwim, // Use persisted value
                onChanged: (newValue) {
                  setState(() {
                    userData.updateNumberOfLapsToSwim(newValue); // Persist the value
                    _distanceToSwim = userData.selectedLength * newValue; // Change variable name
                    userData.calculateDistanceToSwim(newValue, userData.selectedLength); // Update distance to swim
                  });
                },
              ),
            ],
          ),
          DistanceSelector(
            distanceToSwim: _distanceToSwim, // Change variable name
            onDistanceSelected: _selectDistance, 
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
                  final int lapTime = _lapTimes.removeAt(oldIndex);
                  _lapTimes.insert(newIndex, lapTime);
                  final Color borderColor = _borderColors.removeAt(oldIndex);
                  _borderColors.insert(newIndex, borderColor);
                  final int distanceSwum = _distancesSwum.removeAt(oldIndex);
                  _distancesSwum.insert(newIndex, distanceSwum);
                });
              },
              children: <Widget>[
                for (int index = 0; index < userData.swimmerNames.length; index++)
                  ListTile(
                    key: ValueKey(userData.swimmerNames[index]),
                    title: Row(
                      children: [
                        Expanded(child: SwimmerName(name: userData.swimmerNames[index])),
                        PlayButton(
                          key: _playButtonKeys[index],
                          onPressed: () {
                            if (_distancesSwum[index] < _distanceToSwim) { // Change variable name
                              userData.startTimer(index);
                            }
                          },
                          onTimeUpdate: (milliseconds) {
                            setState(() {
                              if (!_highlighted[index]) {
                                _lapTimes[index] = milliseconds;
                              }
                            });
                          },
                          onLapPressed: (milliseconds) => _handleLapPress(index, milliseconds),
                          canStart: _distancesSwum[index] < _distanceToSwim, // Change variable name
                        ),
                        Container(
                          color: _highlighted[index] ? Colors.blue : Colors.transparent,
                          child: TimeDisplay(
                            milliseconds: _highlighted[index] ? _lapTimes[index] : userData.millisecondsList[index], // Display final time if available
                            borderColor: _borderColors[index],
                            borderWidth: 2.0, // Ensure consistent border width
                            borderRadius: BorderRadius.circular(10.0), // Ensure consistent border radius
                          ),
                        ),
                        DistanceSwum(distance: _distancesSwum[index]),
                        ResetButton(onPressed: () => _resetTimer(index)),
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
