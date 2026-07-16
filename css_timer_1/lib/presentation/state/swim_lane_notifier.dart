import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/entities/swimmer_state.dart';
import '../../domain/repositories/swim_session_repository.dart';

class SwimLaneNotifier extends ChangeNotifier {
  final SwimSessionRepository _repository;
  
  List<SwimmerState> _swimmers = [];
  final Map<int, Timer?> _activeTimers = {};
  bool _isLoading = false;

  SwimLaneNotifier({required SwimSessionRepository repository}) : _repository = repository;

  List<SwimmerState> get swimmers => _swimmers;
  bool get isLoading => _isLoading;

  /// High-Level State Action: Initialises a fresh, synced race tracking view
  Future<void> initialiseLaneRoster(List<String> names) async {
    _isLoading = true;
    notifyListeners();

    await _repository.saveSwimmerNames(names);
    
    _swimmers = List.generate(names.length, (index) {
      return SwimmerState(
        index: index,
        name: names[index],
        lapTimes: const [],
        currentElapsedTime: 0,
        distanceSwum: 0,
        status: SwimmerStatus.resting,
      );
    });

    _isLoading = false;
    notifyListeners();
  }

  /// High-Level State Action: Starts an independent background ticker loop for an athlete
  void startSwimmerClock(int swimmerIndex) {
    if (_activeTimers[swimmerIndex] != null) return; // Clock is already active

    _activeTimers[swimmerIndex] = Timer.periodic(const Duration(milliseconds: 10), (timer) {
      final listIndex = _swimmers.indexWhere((s) => s.index == swimmerIndex);
      if (listIndex != -1) {
        _swimmers[listIndex] = _swimmers[listIndex].copyWith(
          currentElapsedTime: _swimmers[listIndex].currentElapsedTime + 10,
        );
        notifyListeners(); // Deterministic visual frame refreshes
      }
    });
  }

  /// High-Level State Action: Pauses a specific swimmer's tracking timeline loop
  void stopSwimmerClock(int swimmerIndex) {
    _activeTimers[swimmerIndex]?.cancel();
    _activeTimers[swimmerIndex] = null;
    notifyListeners();
  }

  /// High-Level State Action: Updates an athlete's metrics following a functional lap tap evaluation
  void updateSwimmerState(int swimmerIndex, SwimmerState updatedState) {
    final listIndex = _swimmers.indexWhere((s) => s.index == swimmerIndex);
    if (listIndex != -1) {
      _swimmers[listIndex] = updatedState;
      if (updatedState.status == SwimmerStatus.completed) {
        stopSwimmerClock(swimmerIndex);
      }
      notifyListeners();
    }
  }

  @override
  void dispose() {
    for (final timer in _activeTimers.values) {
      timer?.cancel();
    }
    super.dispose();
  }
}
