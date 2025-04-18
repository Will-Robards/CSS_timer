import 'package:flutter/material.dart';
import 'dart:async';

class UserData extends ChangeNotifier {
  List<String> swimmerNames;
  int numberOfSwimmers;
  String? selectedUnit;
  int selectedLanes;
  int poolLength; // Change poolLength to an integer
  List<int> _millisecondsList = [];
  List<Timer?> _timers = [];
  int numberOfLaps = 0;
  int distanceToSwimLong = 200; // Rename from distanceToSwim
  int numberOfLapsToSwimLong = 2; // Rename from numberOfLapsToSwim
  final List<int> _distancesSwumLong = []; // Rename from _distancesSwum
  final List<List<int>> _lapTimesLong = []; // Rename from _lapTimes
  final List<int> _finalTimesLong = []; // Rename from _finalTimes

  UserData({
    required this.swimmerNames,
    this.numberOfSwimmers = 1,
    this.selectedUnit = 'Meters', // Default to "Meters"
    this.selectedLanes = 1,
    this.poolLength = 25, 
    this.distanceToSwimLong = 200,
  }) {
    _initializeTimers();
    calculateDistanceToSwim(numberOfLapsToSwimLong, poolLength);
    _distancesSwumLong.addAll(List.generate(swimmerNames.length, (index) => 0)); // Initialize distancesSwumLong
    _lapTimesLong.addAll(List.generate(swimmerNames.length, (index) => [])); // Initialize lapTimesLong
    _finalTimesLong.addAll(List.generate(swimmerNames.length, (index) => 0)); // Initialize finalTimesLong
  }

  List<int> get millisecondsList => _millisecondsList;
  List<List<int>> get lapTimesLong => _lapTimesLong; // Rename getter
  List<int> get finalTimesLong => _finalTimesLong; // Rename getter

  void _initializeTimers() {
    _millisecondsList = List<int>.filled(swimmerNames.length, 0, growable: true);
    _timers = List<Timer?>.filled(swimmerNames.length, null, growable: true);
    _distancesSwumLong.addAll(List.generate(swimmerNames.length, (index) => 0)); // Initialize distancesSwumLong
    _lapTimesLong.addAll(List.generate(swimmerNames.length, (index) => [])); // Initialize lapTimesLong
    _finalTimesLong.addAll(List.generate(swimmerNames.length, (index) => 0)); // Initialize finalTimesLong
  }

  void reorderTimers(int oldIndex, int newIndex) {
    final Timer? timer = _timers.removeAt(oldIndex);
    _timers.insert(newIndex, timer);
  }

  void startTimer(int index) {
    if (_distancesSwumLong[index] < distanceToSwimLong) { // Use distancesSwumLong
      _timers[index]?.cancel();
      _timers[index] = Timer.periodic(const Duration(milliseconds: 100), (timer) { // Adjusted to 100 milliseconds
        _millisecondsList[index] += 100; // Adjusted to 100 milliseconds
        notifyListeners();
      });
    }
  }

  void stopTimer(int index) {
    _timers[index]?.cancel();
    _finalTimesLong[index] = _millisecondsList[index]; // Save final time to finalTimesLong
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

  void saveLapTime(int index, int milliseconds) {
    _lapTimesLong[index].add(milliseconds); // Save lap time to lapTimesLong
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
      _distancesSwumLong.add(0); // Add initial distancesSwumLong
      _lapTimesLong.add([]); // Add initial lapTimesLong
      _finalTimesLong.add(0); // Add initial finalTimesLong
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
}
