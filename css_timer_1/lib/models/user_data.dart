import 'package:flutter/material.dart';
import 'dart:async';

class UserData extends ChangeNotifier {
  List<String> swimmerNames;
  int numberOfSwimmers;
  int selectedLength; // Change selectedLength to an integer
  String? selectedUnit;
  int selectedLanes;
  int poolLength; // Change poolLength to an integer
  List<int> _millisecondsList = [];
  List<Timer?> _timers = [];
  int numberOfLaps = 0;
  int distanceToSwim = 0; // Add this property
  int selectedDistance = 200;
  int numberOfLapsToSwim = 2; // Add this property
  final List<int> _distancesSwum = []; // Add distancesSwum list
  final List<List<int>> _lapTimes = []; // Add lapTimes list
  final List<int> _finalTimes = []; // Add finalTimes list

  UserData({
    required this.swimmerNames,
    this.numberOfSwimmers = 1,
    this.selectedLength = 25, 
    this.selectedUnit = 'm',
    this.selectedLanes = 1,
    this.poolLength = 25, 
    this.distanceToSwim = 200,
  }) {
    _initializeTimers();
    calculateDistanceToSwim(numberOfLapsToSwim, selectedLength);
    _distancesSwum.addAll(List.generate(swimmerNames.length, (index) => 0)); // Initialize distancesSwum
    _lapTimes.addAll(List.generate(swimmerNames.length, (index) => [])); // Initialize lapTimes
    _finalTimes.addAll(List.generate(swimmerNames.length, (index) => 0)); // Initialize finalTimes
  }

  List<int> get millisecondsList => _millisecondsList;
  List<List<int>> get lapTimes => _lapTimes; // Add getter for lapTimes
  List<int> get finalTimes => _finalTimes; // Add getter for finalTimes

  void _initializeTimers() {
    _millisecondsList = List<int>.filled(swimmerNames.length, 0, growable: true);
    _timers = List<Timer?>.filled(swimmerNames.length, null, growable: true);
  }

  void reorderTimers(int oldIndex, int newIndex) {
    final Timer? timer = _timers.removeAt(oldIndex);
    _timers.insert(newIndex, timer);
  }

  void startTimer(int index) {
    if (_distancesSwum[index] < selectedDistance) { // Check if distance swum is less than selected distance
      _timers[index]?.cancel();
      _timers[index] = Timer.periodic(const Duration(milliseconds: 100), (timer) { // Adjusted to 100 milliseconds
        _millisecondsList[index] += 100; // Adjusted to 100 milliseconds
        notifyListeners();
      });
    }
  }

  void stopTimer(int index) {
    _timers[index]?.cancel();
    _finalTimes[index] = _millisecondsList[index]; // Save final time
    notifyListeners();
  }

  void resetTimer(int index) {
    _timers[index]?.cancel();
    _millisecondsList[index] = 0;
    _distancesSwum[index] = 0; // Reset distance swum
    _lapTimes[index].clear(); // Reset lap times
    _finalTimes[index] = 0; // Reset final time
    notifyListeners();
  }

  void saveLapTime(int index, int milliseconds) {
    _lapTimes[index].add(milliseconds); // Save lap time
    notifyListeners();
  }

  void saveData(List<String> names, int swimmers) {
    swimmerNames = names;
    numberOfSwimmers = swimmers;
    _initializeTimers();
    notifyListeners();
  }

  void savePoolLength(int length) {
    poolLength = length; // Save pool length as an integer
    calculateDistanceToSwim(numberOfLapsToSwim, length);
    notifyListeners();
  }

  void updateSelectedLength(int length) {
    selectedLength = length;
    if (length != 25 && length != 50) {
      poolLength = length; // Update poolLength if custom length is selected
    }
    calculateDistanceToSwim(numberOfLapsToSwim, length);
    notifyListeners();
  }

  void updateSelectedDistance(int distance) {
    selectedDistance = distance;
    calculateDistanceToSwim(numberOfLapsToSwim, selectedLength);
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
      _timers.add(null);
      _distancesSwum.add(0); // Add initial distance swum
      _lapTimes.add([]); // Add initial lap times
      _finalTimes.add(0); // Add initial final time
    }
    notifyListeners();
  }

  void updateNumberOfLapsToSwim(int laps) { // Add this method
    numberOfLapsToSwim = laps;
    notifyListeners();
  }

  void updateDistanceToSwim(int distance) { // Add this method
    distanceToSwim = distance;
    notifyListeners();
  }

  Map<String, dynamic> loadData() {
    return {
      'swimmerNames': swimmerNames,
      'numberOfSwimmers': numberOfSwimmers,
      'selectedLength': selectedLength,
      'selectedUnit': selectedUnit,
      'selectedLanes': selectedLanes,
      'poolLength': poolLength,
      'numberOfLapsToSwim': numberOfLapsToSwim, // Add this property
      'distanceToSwim': distanceToSwim, // Add this property
    };
  }

  void clearData() {
    selectedLength = 25;
    selectedUnit = null;
    selectedLanes = 1;
    poolLength = 25; // Reset pool length to default integer value
    distanceToSwim = 200; // Reset distanceToSwim to default value
    notifyListeners();
  }

  void clearSwimmerNames() {
    swimmerNames = [];
    _initializeTimers();
    numberOfSwimmers = 1;
    notifyListeners();
  }

  void calculateDistanceToSwim(int laps, int poolLength) {
    distanceToSwim = (laps * poolLength).ceil();
   // numberOfLaps = (distanceToSwim / 2).ceil();
    notifyListeners();
  }
}
