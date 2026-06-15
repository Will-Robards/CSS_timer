import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/entities/swimmer_state.dart';

class UserData extends ChangeNotifier {
  List<String> swimmerNames;
  int numberOfSwimmers;
  String? selectedUnit;
  int selectedLanes;
  int poolLength;
  
  int distanceToSwimLong;
  int distanceToSwimShort;
  int numberOfLapsToSwimLong;
  int numberOfLapsToSwimShort;

  // Internal atomic lists of unified domain entities replacing the 14 parallel tracking arrays
  List<SwimmerState> _longSwimmers = [];
  List<SwimmerState> _shortSwimmers = [];

  List<Timer?> _timersLong = [];
  List<Timer?> _timersShort = [];
  List<bool> _isTimerRunningLong = [];
  List<bool> _isTimerRunningShort = [];

  UserData({
    required this.swimmerNames,
    this.numberOfSwimmers = 1,
    this.selectedUnit = 'meters',
    this.selectedLanes = 1,
    this.poolLength = 25,  
    this.distanceToSwimLong = 400,
    this.distanceToSwimShort = 100,
    this.numberOfLapsToSwimLong = 8,
    this.numberOfLapsToSwimShort = 2,
  }) {
    _initializeTimers();
  }

  // Pure Proxy Getters: Safely maps atomic domain entity state values back 
  // into the specific structures your user interface layer expects.
  List<int> get millisecondsList => _longSwimmers.map((s) => s.currentElapsedTime).toList();
  List<int> get millisecondsListShort => _shortSwimmers.map((s) => s.currentElapsedTime).toList();
  List<List<int>> get lapTimesLong => _longSwimmers.map((s) => s.lapTimes).toList();
  List<List<int>> get lapTimesShort => _shortSwimmers.map((s) => s.lapTimes).toList();
  List<int> get distancesSwumLong => _longSwimmers.map((s) => s.distanceSwum).toList();
  List<int> get distancesSwumShort => _shortSwimmers.map((s) => s.distanceSwum).toList();
  List<bool> get isTimerRunningLong => _isTimerRunningLong;
  List<bool> get isTimerRunningShort => _isTimerRunningShort;

  List<int> get finalTimesLong => _longSwimmers.map((s) => s.currentElapsedTime).toList();
  List<int> get finalTimesShort => _shortSwimmers.map((s) => s.currentElapsedTime).toList();


  void _initializeTimers() {
    // Teardown any running loops to prevent background thread memory leaks
    for (final timer in _timersLong) { timer?.cancel(); }
    for (final timer in _timersShort) { timer?.cancel(); }

    _timersLong = List<Timer?>.filled(swimmerNames.length, null, growable: true);
    _timersShort = List<Timer?>.filled(swimmerNames.length, null, growable: true);
    _isTimerRunningLong = List<bool>.filled(swimmerNames.length, false, growable: true);
    _isTimerRunningShort = List<bool>.filled(swimmerNames.length, false, growable: true);

    _longSwimmers = List.generate(swimmerNames.length, (i) => SwimmerState(
      index: i,
      name: swimmerNames[i],
      lapTimes: const [],
      currentElapsedTime: 0,
      distanceSwum: 0,
      status: SwimmerStatus.resting,
    ));

    _shortSwimmers = List.generate(swimmerNames.length, (i) => SwimmerState(
      index: i,
      name: swimmerNames[i],
      lapTimes: const [],
      currentElapsedTime: 0,
      distanceSwum: 0,
      status: SwimmerStatus.resting,
    ));
  }

  void startTimer(int index) {
    if (index >= _longSwimmers.length) return;
    if (_longSwimmers[index].distanceSwum < distanceToSwimLong) {
      _timersLong[index]?.cancel();
      _isTimerRunningLong[index] = true;
      _timersLong[index] = Timer.periodic(const Duration(milliseconds: 100), (timer) {
        _longSwimmers[index] = _longSwimmers[index].copyWith(
          currentElapsedTime: _longSwimmers[index].currentElapsedTime + 100,
        );
        notifyListeners();
      });
      notifyListeners();
    }
  }

  void stopTimer(int index) {
    if (index >= _longSwimmers.length) return;
    _timersLong[index]?.cancel();
    _isTimerRunningLong[index] = false;
    _longSwimmers[index] = _longSwimmers[index].copyWith(
      status: SwimmerStatus.completed,
    );
    notifyListeners();
  }

  void startTimerShort(int index) {
    if (index >= _shortSwimmers.length) return;
    if (_shortSwimmers[index].distanceSwum < distanceToSwimShort) {
      _timersShort[index]?.cancel();
      _isTimerRunningShort[index] = true;
      _timersShort[index] = Timer.periodic(const Duration(milliseconds: 100), (timer) {
        _shortSwimmers[index] = _shortSwimmers[index].copyWith(
          currentElapsedTime: _shortSwimmers[index].currentElapsedTime + 100,
        );
        notifyListeners();
      });
      notifyListeners();
    }
  }

  void stopTimerShort(int index) {
    if (index >= _shortSwimmers.length) return;
    _timersShort[index]?.cancel();
    _isTimerRunningShort[index] = false;
    _shortSwimmers[index] = _shortSwimmers[index].copyWith(
      status: SwimmerStatus.completed,
    );
    notifyListeners();
  }

  // Supporting both polymorphic naming configurations to secure interface continuity
  void resetTimer(int index) => resetTimerLong(index);

  void resetTimerLong(int index) {
    if (index >= _longSwimmers.length) return;
    _timersLong[index]?.cancel();
    _isTimerRunningLong[index] = false;
    _longSwimmers[index] = SwimmerState(
      index: index,
      name: swimmerNames[index],
      lapTimes: const [],
      currentElapsedTime: 0,
      distanceSwum: 0,
      status: SwimmerStatus.resting,
    );
    notifyListeners();
  }

  void resetTimerShort(int index) {
    if (index >= _shortSwimmers.length) return;
    _timersShort[index]?.cancel();
    _isTimerRunningShort[index] = false;
    _shortSwimmers[index] = SwimmerState(
      index: index,
      name: swimmerNames[index],
      lapTimes: const [],
      currentElapsedTime: 0,
      distanceSwum: 0,
      status: SwimmerStatus.resting,
    );
    notifyListeners();
  }

  void saveLapTimeLong(int index, int milliseconds) {
    if (index >= _longSwimmers.length) return;
    final updatedLaps = List<int>.from(_longSwimmers[index].lapTimes)..add(milliseconds);
    _longSwimmers[index] = _longSwimmers[index].copyWith(lapTimes: updatedLaps);
    notifyListeners();
  }

  void saveLapTimeShort(int index, int milliseconds) {
    if (index >= _shortSwimmers.length) return;
    final updatedLaps = List<int>.from(_shortSwimmers[index].lapTimes)..add(milliseconds);
    _shortSwimmers[index] = _shortSwimmers[index].copyWith(lapTimes: updatedLaps);
    notifyListeners();
  }

  void incrementDistanceSwumLong(int index, int increment) {
    if (index >= _longSwimmers.length) return;
    _longSwimmers[index] = _longSwimmers[index].copyWith(
      distanceSwum: _longSwimmers[index].distanceSwum + increment,
    );
    notifyListeners();
  }

  void incrementDistanceSwumShort(int index, int increment) {
    if (index >= _shortSwimmers.length) return;
    _shortSwimmers[index] = _shortSwimmers[index].copyWith(
      distanceSwum: _shortSwimmers[index].distanceSwum + increment,
    );
    notifyListeners();
  }

  void saveData(List<String> names, int swimmers) {
    swimmerNames = names;
    numberOfSwimmers = swimmers;
    _initializeTimers();
    notifyListeners();
  }

  void updatePoolLength(int length) {
    poolLength = length;
    notifyListeners();
  }

  void updateSelectedUnit(String? unit) {
    selectedUnit = unit;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final timer in _timersLong) { timer?.cancel(); }
    for (final timer in _timersShort) { timer?.cancel(); }
    super.dispose();
  }
}
