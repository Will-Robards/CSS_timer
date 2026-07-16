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

  // Track the actual running clocks keyed directly to the athlete's Name String!
  // This means a clock loop is welded to the human, completely decoupled from list indices.
  final Map<String, Timer?> _clocksLong = {};
  final Map<String, Timer?> _clocksShort = {};
  final Map<String, bool> _runningLong = {};
  final Map<String, bool> _runningShort = {};

  // 🚀 HOISTED FROM UI LAYER: Persistent global sheets for UI Freeze and Highlight states
  // Keyed securely to name strings so they remain locked to individual athletes during reorders and tab changes.
  final Map<String, bool> _uiHighlights = {};
  final Map<String, int> _frozenDisplayTimes = {};

  List<SwimmerState> _longSwimmers = [];
  List<SwimmerState> _shortSwimmers = [];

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

  // Pure Proxy Getters matching the exact signatures expected by your UI layers
  List<int> get millisecondsList => _longSwimmers.map((s) => s.currentElapsedTime).toList();
  List<int> get millisecondsListShort => _shortSwimmers.map((s) => s.currentElapsedTime).toList();
  List<List<int>> get lapTimesLong => _longSwimmers.map((s) => s.lapTimes).toList();
  List<List<int>> get lapTimesShort => _shortSwimmers.map((s) => s.lapTimes).toList();
  List<int> get distancesSwumLong => _longSwimmers.map((s) => s.distanceSwum).toList();
  List<int> get distancesSwumShort => _shortSwimmers.map((s) => s.distanceSwum).toList();
  
  // These maps track cleanly against the active layout index dynamically
  List<bool> get isTimerRunningLong => _longSwimmers.map((s) => _runningLong[s.name] ?? false).toList();
  List<bool> get isTimerRunningShort => _shortSwimmers.map((s) => _runningShort[s.name] ?? false).toList();

  List<int> get finalTimesLong => _longSwimmers.map((s) => s.currentElapsedTime).toList();
  List<int> get finalTimesShort => _shortSwimmers.map((s) => s.currentElapsedTime).toList();

  List<SwimmerState> get longSwimmers => _longSwimmers.where((s) => s.name.trim().isNotEmpty).toList();
  List<SwimmerState> get shortSwimmers => _shortSwimmers.where((s) => s.name.trim().isNotEmpty).toList();


  // Public getters to allow screens to read the transient UI state cleanly
  Map<String, bool> get uiHighlights => _uiHighlights;
  Map<String, int> get frozenDisplayTimes => _frozenDisplayTimes;

  // UI Control Methods for freezing/unfreezing clocks
  void freezeSwimmerTime(String name, int freezeTimeMs) {
    _uiHighlights[name] = true;
    _frozenDisplayTimes[name] = freezeTimeMs;
    notifyListeners();
  }

  void clearSwimmerFreeze(String name) {
    _uiHighlights[name] = false;
    _frozenDisplayTimes.remove(name);
    notifyListeners();
  }

  void _initializeTimers() {
    // 1. Create temporary deep copies of our current running status mappings
    final Map<String, bool> oldRunningLong = Map<String, bool>.from(_runningLong);
    final Map<String, bool> oldRunningShort = Map<String, bool>.from(_runningShort);
    final Map<String, Timer?> oldClocksLong = Map<String, Timer?>.from(_clocksLong);
    final Map<String, Timer?> oldClocksShort = Map<String, Timer?>.from(_clocksShort);

    // Keep references to previous swimmer objects to map names altered on the fly
    final List<SwimmerState> oldLongList = List<SwimmerState>.from(_longSwimmers);
    final List<SwimmerState> oldShortList = List<SwimmerState>.from(_shortSwimmers);

    // Clear tracking sheets to rebuild them clean matching the fresh roster configuration
    _clocksLong.clear();
    _clocksShort.clear();
    _runningLong.clear();
    _runningShort.clear();

    // 2. Re-generate the swimmer list matching the new profile layout sequence
    _longSwimmers = List.generate(swimmerNames.length, (i) {
      final String name = swimmerNames[i];
      
      // Step A: Check if this name existed previously anywhere (Matches a Reorder)
      final oldMatchIdx = oldLongList.indexWhere((s) => s.name == name);
      
      if (oldMatchIdx != -1) {
        final old = oldLongList[oldMatchIdx];
        _runningLong[name] = oldRunningLong[old.name] ?? false;
        return SwimmerState(
          index: i,
          name: name,
          lapTimes: old.lapTimes,
          currentElapsedTime: old.currentElapsedTime,
          distanceSwum: old.distanceSwum,
          status: old.status,
          isHighlighted: old.isHighlighted,
        );
      } 
      
      // Step B: If name is totally new, check if we are altering a name on the fly in row 'i'
      if (i < oldLongList.length) {
        final oldAtRow = oldLongList[i];
        _runningLong[name] = oldRunningLong[oldAtRow.name] ?? false;
        return SwimmerState(
          index: i,
          name: name, 
          lapTimes: oldAtRow.lapTimes,
          currentElapsedTime: oldAtRow.currentElapsedTime,
          distanceSwum: oldAtRow.distanceSwum,
          status: oldAtRow.status,
          isHighlighted: oldAtRow.isHighlighted,
        );
      }

      // Step C: Entirely fresh swimmer added to a new row slot
      return SwimmerState(
        index: i,
        name: name,
        lapTimes: const [],
        currentElapsedTime: 0,
        distanceSwum: 0,
        status: SwimmerStatus.resting,
      );
    });

    _shortSwimmers = List.generate(swimmerNames.length, (i) {
      final String name = swimmerNames[i];
      
      // Step A: Check if this name existed previously anywhere (Matches a Reorder)
      final oldMatchIdx = oldShortList.indexWhere((s) => s.name == name);
      
      if (oldMatchIdx != -1) {
        final old = oldShortList[oldMatchIdx];
        _runningShort[name] = oldRunningShort[old.name] ?? false;
        return SwimmerState(
          index: i,
          name: name,
          lapTimes: old.lapTimes,
          currentElapsedTime: old.currentElapsedTime,
          distanceSwum: old.distanceSwum,
          status: old.status,
          isHighlighted: old.isHighlighted,
        );
      } 
      
      // Step B: If name is totally new, check if we are altering a name on the fly in row 'i'
      if (i < oldShortList.length) {
        final oldAtRow = oldShortList[i];
        _runningShort[name] = oldRunningShort[oldAtRow.name] ?? false;
        return SwimmerState(
          index: i,
          name: name,
          lapTimes: oldAtRow.lapTimes,
          currentElapsedTime: oldAtRow.currentElapsedTime,
          distanceSwum: oldAtRow.distanceSwum,
          status: oldAtRow.status,
          isHighlighted: oldAtRow.isHighlighted,
        );
      }

      return SwimmerState(
        index: i,
        name: name,
        lapTimes: const [],
        currentElapsedTime: 0,
        distanceSwum: 0,
        status: SwimmerStatus.resting,
      );
    });

    // 3. CLEANUP: Cancel ALL old timers to force a clean closure rebind.
    // This blocks old timers from running or searching for obsolete string tags.
    oldClocksLong.forEach((name, timer) => timer?.cancel());
    oldClocksShort.forEach((name, timer) => timer?.cancel());

    // Defensive cleanup: Clear temporary display configurations if an athlete was removed completely
    final Set<String> currentRoster = swimmerNames.toSet();
    _uiHighlights.keys.where((name) => !currentRoster.contains(name)).toList().forEach((name) {
      _uiHighlights.remove(name);
      _frozenDisplayTimes.remove(name);
    });

    // 4. Dynamic Engine Loop Hook: Spawn fresh, pristine timers only for runners 
    // flagged as active in our updated registers
    for (int i = 0; i < swimmerNames.length; i++) {
      final String name = swimmerNames[i];
      
      if (_runningLong[name] == true && _longSwimmers[i].distanceSwum < distanceToSwimLong) {
        _clocksLong[name] = Timer.periodic(const Duration(milliseconds: 100), (timer) {
          final int currentIdx = _longSwimmers.indexWhere((s) => s.name == name);
          if (currentIdx != -1) {
            _longSwimmers[currentIdx] = _longSwimmers[currentIdx].copyWith(
              currentElapsedTime: _longSwimmers[currentIdx].currentElapsedTime + 100,
            );
            notifyListeners();
          }
        });
      }
      
      if (_runningShort[name] == true && _clocksShort[name] == null && _shortSwimmers[i].distanceSwum < distanceToSwimShort) {
        _clocksShort[name] = Timer.periodic(const Duration(milliseconds: 100), (timer) {
          final int currentIdx = _shortSwimmers.indexWhere((s) => s.name == name);
          if (currentIdx != -1) {
            _shortSwimmers[currentIdx] = _shortSwimmers[currentIdx].copyWith(
              currentElapsedTime: _shortSwimmers[currentIdx].currentElapsedTime + 100,
            );
            notifyListeners();
          }
        });
      }
    }
  }

  void updateLongSwimmerState(int index, SwimmerState updatedState) {
    if (index >= _longSwimmers.length) return;
    _longSwimmers[index] = updatedState;
    notifyListeners();
  }

  void updateShortSwimmerState(int index, SwimmerState updatedState) {
    if (index >= _shortSwimmers.length) return;
    _shortSwimmers[index] = updatedState;
    notifyListeners();
  }

  void startTimer(int index) {
    if (index >= _longSwimmers.length) return;
    final swimmer = _longSwimmers[index];
    final String name = swimmer.name;

    if (swimmer.distanceSwum < distanceToSwimLong) {
      _clocksLong[name]?.cancel();
      _runningLong[name] = true;

      _longSwimmers[index] = swimmer.copyWith(
        status: swimmer.status == SwimmerStatus.resting ? SwimmerStatus.active : swimmer.status,
      );

      _clocksLong[name] = Timer.periodic(const Duration(milliseconds: 100), (timer) {
        final int currentIdx = _longSwimmers.indexWhere((s) => s.name == name);
        if (currentIdx != -1) {
          _longSwimmers[currentIdx] = _longSwimmers[currentIdx].copyWith(
            currentElapsedTime: _longSwimmers[currentIdx].currentElapsedTime + 100,
          );
          notifyListeners();
        }
      });
      notifyListeners();
    }
  }

  void stopTimer(int index) {
    if (index >= _longSwimmers.length) return;
    final String name = _longSwimmers[index].name;
    
    _clocksLong[name]?.cancel();
    _runningLong[name] = false;
    
    _longSwimmers[index] = _longSwimmers[index].copyWith(
      status: _longSwimmers[index].distanceSwum >= distanceToSwimLong 
          ? SwimmerStatus.completed 
          : SwimmerStatus.active,
    );
    notifyListeners();
  }

  void startTimerShort(int index) {
    if (index >= _shortSwimmers.length) return;
    final swimmer = _shortSwimmers[index];
    final String name = swimmer.name;

    if (swimmer.distanceSwum < distanceToSwimShort) {
      _clocksShort[name]?.cancel();
      _runningShort[name] = true;

      _shortSwimmers[index] = swimmer.copyWith(
        status: swimmer.status == SwimmerStatus.resting ? SwimmerStatus.active : swimmer.status,
      );

      _clocksShort[name] = Timer.periodic(const Duration(milliseconds: 100), (timer) {
        final int currentIdx = _shortSwimmers.indexWhere((s) => s.name == name);
        if (currentIdx != -1) {
          _shortSwimmers[currentIdx] = _shortSwimmers[currentIdx].copyWith(
            currentElapsedTime: _shortSwimmers[currentIdx].currentElapsedTime + 100,
          );
          notifyListeners();
        }
      });
      notifyListeners();
    }
  }

  void stopTimerShort(int index) {
    if (index >= _shortSwimmers.length) return;
    final String name = _shortSwimmers[index].name;
    
    _clocksShort[name]?.cancel();
    _runningShort[name] = false;
    
    _shortSwimmers[index] = _shortSwimmers[index].copyWith(
      status: _shortSwimmers[index].distanceSwum >= distanceToSwimShort 
          ? SwimmerStatus.completed 
          : SwimmerStatus.active,
    );
    notifyListeners();
  }

  void resetTimerLong(int index) {
    if (index >= _longSwimmers.length) return;
    final String name = _longSwimmers[index].name;
    
    _clocksLong[name]?.cancel();
    _clocksLong.remove(name);
    _runningLong.remove(name);

    _longSwimmers[index] = SwimmerState(
      index: index,
      name: name,
      lapTimes: const [],
      currentElapsedTime: 0,
      distanceSwum: 0,
      status: SwimmerStatus.resting,
    );
    notifyListeners();
  }

  void resetTimerShort(int index) {
    if (index >= _shortSwimmers.length) return;
    final String name = _shortSwimmers[index].name;
    
    _clocksShort[name]?.cancel();
    _clocksShort.remove(name);
    _runningShort.remove(name);

    _shortSwimmers[index] = SwimmerState(
      index: index,
      name: name,
      lapTimes: const [],
      currentElapsedTime: 0,
      distanceSwum: 0,
      status: SwimmerStatus.resting,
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
    for (final timer in _clocksLong.values) { timer?.cancel(); }
    for (final timer in _clocksShort.values) { timer?.cancel(); }
    super.dispose();
  }

  
  String? _csvPath;
  bool _isExporting = false;

  String? get csvPath => _csvPath;
  bool get isExporting => _isExporting;

  void setExporting(bool value) {
    _isExporting = value;
    notifyListeners();
  }

  void setCsvPath(String? path) {
    _csvPath = path;
    notifyListeners();
  }
}