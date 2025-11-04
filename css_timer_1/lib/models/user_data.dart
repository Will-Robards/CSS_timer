import 'package:flutter/material.dart';
import 'dart:async';

class UserData extends ChangeNotifier {
  List<String> swimmerNames;
  int numberOfSwimmers;
  String? selectedUnit;
  int selectedLanes;
  int poolLength; // Change poolLength to an integer
  List<int> _millisecondsList = [];
  List<int> _millisecondsListShort = []; // Add property for short swim milliseconds list
  List<Timer?> _timers = [];
  int numberOfLaps = 0;
  int distanceToSwimLong = 200; // Rename from distanceToSwim
  int numberOfLapsToSwimLong = 2; // Rename from numberOfLapsToSwim
  final List<int> _distancesSwumLong = [];
  final List<int> _distancesSwumShort = []; // Add property for short swim distances
  final List<List<int>> _lapTimesLong = []; // Rename from _lapTimes
  final List<List<int>> _lapTimesShort = []; // Add lapTimesShort for short swim
  final List<int> _finalTimesLong = []; // Rename from _finalTimes
  int distanceToSwimShort = 100; // Add property for short swim distance
  int numberOfLapsToSwimShort = 2; // Add property for short swim laps
  final List<bool> _isTimerRunningLong = [];
  final List<bool> _isTimerRunningShort = [];

  UserData({
    required this.swimmerNames,
    this.numberOfSwimmers = 1,
    this.selectedUnit = 'Meters', // Default to "Meters"
    this.selectedLanes = 1,
    this.poolLength = 25, 
    this.distanceToSwimLong = 200,
    this.distanceToSwimShort = 100, // Initialize short swim distance
  }) {
    _initializeTimers();
    calculateDistanceToSwim(numberOfLapsToSwimLong, poolLength);
    calculateDistanceToSwim(numberOfLapsToSwimShort, poolLength); // Initialize short swim distance
    _distancesSwumLong.addAll(List.generate(swimmerNames.length, (index) => 0)); // Initialize distancesSwumLong
    _lapTimesLong.addAll(List.generate(swimmerNames.length, (index) => [])); // Initialize lapTimesLong
    _finalTimesLong.addAll(List.generate(swimmerNames.length, (index) => 0)); // Initialize finalTimesLong
  }

  List<int> get millisecondsList => _millisecondsList;
  List<int> get millisecondsListShort => _millisecondsListShort; // Add getter for short swim milliseconds list
  List<List<int>> get lapTimesLong => _lapTimesLong; // Rename getter
  List<List<int>> get lapTimesShort => _lapTimesShort; // Getter for short swim lap times
  List<int> get finalTimesLong => _finalTimesLong; // Rename getter
  List<int> get distancesSwumLong => _distancesSwumLong; // Add getter for long swim distances
  List<int> get distancesSwumShort => _distancesSwumShort; // Add getter for short swim distances
  List<bool> get isTimerRunningLong => _isTimerRunningLong;
  List<bool> get isTimerRunningShort => _isTimerRunningShort;

  void incrementDistanceSwumLong(int index, int increment) {
    if (index < _distancesSwumLong.length) {
      _distancesSwumLong[index] += increment;
      notifyListeners();
    }
  }

  void incrementDistanceSwumShort(int index, int increment) {
    if (index < _distancesSwumShort.length) {
      _distancesSwumShort[index] += increment;
      notifyListeners();
    }
  }

  void resetDistanceSwumLong(int index) {
    if (index < _distancesSwumLong.length) {
      _distancesSwumLong[index] = 0;
      notifyListeners();
    }
  }

  void resetDistanceSwumShort(int index) {
    if (index < _distancesSwumShort.length) {
      _distancesSwumShort[index] = 0;
      notifyListeners();
    }
  }

  void setTimerRunningLong(int index, bool running) {
    if (index < _isTimerRunningLong.length) {
      _isTimerRunningLong[index] = running;
      notifyListeners();
    }
  }

  void setTimerRunningShort(int index, bool running) {
    if (index < _isTimerRunningShort.length) {
      _isTimerRunningShort[index] = running;
      notifyListeners();
    }
  }

  void _initializeTimers() {
    _millisecondsList = List<int>.filled(swimmerNames.length, 0, growable: true);
    _millisecondsListShort = List<int>.filled(swimmerNames.length, 0, growable: true);
    _timers = List<Timer?>.filled(swimmerNames.length, null, growable: true);
    _distancesSwumLong.addAll(List.generate(swimmerNames.length, (index) => 0));
    _lapTimesLong.addAll(List.generate(swimmerNames.length, (index) => []));
    _lapTimesShort.addAll(List.generate(swimmerNames.length, (index) => [])); // Initialize lapTimesShort
    _finalTimesLong.addAll(List.generate(swimmerNames.length, (index) => 0));
    _isTimerRunningLong.clear();
    _isTimerRunningLong.addAll(List.generate(swimmerNames.length, (index) => false));
    _isTimerRunningShort.clear();
    _isTimerRunningShort.addAll(List.generate(swimmerNames.length, (index) => false));
  }

  void reorderTimers(int oldIndex, int newIndex) {
    final Timer? timer = _timers.removeAt(oldIndex);
    _timers.insert(newIndex, timer);
  }

  void reorderTimersShort(int oldIndex, int newIndex) { // Add method for short swim timers
    final Timer? timer = _timers.removeAt(oldIndex);
    _timers.insert(newIndex, timer);
  }

  void startTimer(int index) {
    if (_distancesSwumLong[index] < distanceToSwimLong) {
      _timers[index]?.cancel();
      _timers[index] = Timer.periodic(const Duration(milliseconds: 100), (timer) {
        _millisecondsList[index] += 100;
        notifyListeners();
      });
      setTimerRunningLong(index, true);
    }
  }

  void stopTimer(int index) {
    _timers[index]?.cancel();
    _finalTimesLong[index] = _millisecondsList[index];
    setTimerRunningLong(index, false);
    notifyListeners();
  }

  void startTimerShort(int index) {
    if (_millisecondsListShort[index] < distanceToSwimShort) {
      _timers[index]?.cancel();
      _timers[index] = Timer.periodic(const Duration(milliseconds: 100), (timer) {
        _millisecondsListShort[index] += 100;
        notifyListeners();
      });
      setTimerRunningShort(index, true);
    }
  }

  void stopTimerShort(int index) {
    _timers[index]?.cancel();
    setTimerRunningShort(index, false);
    notifyListeners();
  }

  void resetTimer(int index) {
    _timers[index]?.cancel();
    _millisecondsList[index] = 0;
    _distancesSwumLong[index] = 0; // Reset distancesSwumLong
    _lapTimesLong[index].clear(); // Reset lapTimesLong
    _finalTimesLong[index] = 0; // Reset finalTimesLong
    notifyListeners();
  }

  void resetTimerShort(int index) { // Update to reset short swim milliseconds
    _timers[index]?.cancel();
    _millisecondsListShort[index] = 0; // Reset short swim milliseconds
    notifyListeners();
  }

  void saveLapTimeLong(int index, int milliseconds) { // Rename method for long swim lap times
    _lapTimesLong[index].add(milliseconds); // Save lap time to lapTimesLong
    notifyListeners();
  }

  void saveLapTimeShort(int index, int milliseconds) { // Update to save to lapTimesShort
    _lapTimesShort[index].add(milliseconds);
    notifyListeners();
  }

  void saveData(List<String> names, int swimmers) {
    swimmerNames = names;
    numberOfSwimmers = swimmers;
    _initializeTimers();
    notifyListeners();
  }

  void updatePoolLength(int length) {
    poolLength = length; // Update poolLength
    calculateDistanceToSwim(numberOfLapsToSwimLong, length);
    calculateDistanceToSwimShort(numberOfLapsToSwimShort, length); // Recalculate short swim distance
    notifyListeners();
  }

  void updateSelectedUnit(String? unit) {
    selectedUnit = unit;
    notifyListeners();
  }

  void updateSwimmerName(int index, String name) {
    if (index < swimmerNames.length) {
      swimmerNames[index] = name;
    } else {
      swimmerNames.add(name);
      _millisecondsList.add(0);
      _millisecondsListShort.add(0);
      _timers.add(null);
      _distancesSwumLong.add(0);
      _distancesSwumShort.add(0); // Ensure short swim distances are extended
      _lapTimesLong.add([]);
      _lapTimesShort.add([]); // Ensure short swim lap times are extended
      _finalTimesLong.add(0);
      _isTimerRunningLong.add(false);
      _isTimerRunningShort.add(false);
    }
    notifyListeners();
  }

  void updateNumberOfLapsToSwimLong(int laps) { // Rename method
    numberOfLapsToSwimLong = laps;
    notifyListeners();
  }

  void updateDistanceToSwimLong(int distance) { // Rename method
    distanceToSwimLong = distance;
    notifyListeners();
  }

  void updateDistanceToSwimShort(int distance) { // Add method for short swim distance
    distanceToSwimShort = distance;
    notifyListeners();
  }

  void updateNumberOfLapsToSwimShort(int laps) { // Update short swim laps
    numberOfLapsToSwimShort = laps;
    calculateDistanceToSwimShort(laps, poolLength); // Recalculate short swim distance
    notifyListeners();
  }

  Map<String, dynamic> loadData() {
    return {
      'swimmerNames': swimmerNames,
      'numberOfSwimmers': numberOfSwimmers,
      'selectedUnit': selectedUnit,
      'selectedLanes': selectedLanes,
      'poolLength': poolLength,
      'numberOfLapsToSwimLong': numberOfLapsToSwimLong, // Rename property
      'distanceToSwimLong': distanceToSwimLong, // Rename property
    };
  }

  void clearData() {
    selectedUnit = null;
    selectedLanes = 1;
    poolLength = 25; // Reset pool length to default integer value
    distanceToSwimLong = 200; // Reset distanceToSwimLong to default value
    notifyListeners();
  }

  void clearSwimmerNames() {
    swimmerNames = [];
    _initializeTimers();
    numberOfSwimmers = 1;
    notifyListeners();
  }

  void calculateDistanceToSwim(int laps, int poolLength) { // Update to use numberOfLapsToSwimLong
    distanceToSwimLong = (laps * poolLength).ceil();
    notifyListeners();
  }

  void calculateDistanceToSwimShort(int laps, int poolLength) { // Add method for short swim calculation
    distanceToSwimShort = (laps * poolLength).ceil();
    notifyListeners();
  }
}
