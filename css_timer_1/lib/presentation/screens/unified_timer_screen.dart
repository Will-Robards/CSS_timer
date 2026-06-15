import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../infrastructure/data_providers/user_data.dart'; 
import '../../domain/entities/swim_trial_type.dart';
import '../../domain/entities/swimmer_state.dart';
import '../../domain/entities/pool_config.dart';
import '../../domain/usecases/process_lap_tap.dart';
import '../../domain/usecases/reorder_swimmers.dart';
import '../widgets/swimmer_telemetry_card.dart'; // 🚀 FIXED: Wired up to the correct, unified external component
import '../theme/app_colors.dart';

class UnifiedTimerScreen extends StatefulWidget {
  final SwimTrialType trialType;
  final ProcessLapTap processLapTap;
  final ReorderSwimmers reorderSwimmers;

  const UnifiedTimerScreen({
    super.key,
    required this.trialType,
    this.processLapTap = const ProcessLapTap(),
    this.reorderSwimmers = const ReorderSwimmers(),
  });

  @override
  State<UnifiedTimerScreen> createState() => _UnifiedTimerScreenState();
}

class _UnifiedTimerScreenState extends State<UnifiedTimerScreen> with AutomaticKeepAliveClientMixin {
  List<SwimmerState> _activeSwimmersInLane = [];
  final Map<int, bool> _uiHighlights = {};
  final Map<int, int> _frozenDisplayTimes = {};

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userData = Provider.of<UserData>(context);

    if (_activeSwimmersInLane.length > userData.swimmerNames.length) {
      setState(() {
        _activeSwimmersInLane = _activeSwimmersInLane
            .where((swimmer) => swimmer.index < userData.swimmerNames.length)
            .toList();
      });
    }

    final existingIndices = _activeSwimmersInLane.map((s) => s.index).toSet();

    for (int i = 0; i < userData.swimmerNames.length; i++) {
      if (!existingIndices.contains(i)) {
        final bool possessesLongData = userData.lapTimesLong.length > i;
        final bool possessesShortData = userData.lapTimesShort.length > i;
        final bool possessesTimeData = userData.millisecondsList.length > i;
        final bool possessesTimeShortData = userData.millisecondsListShort.length > i;
        final bool possessesDistLong = userData.distancesSwumLong.length > i;
        final bool possessesDistShort = userData.distancesSwumShort.length > i;

        _activeSwimmersInLane.add(
          SwimmerState(
            index: i,                         
            name: userData.swimmerNames[i],   
            lapTimes: widget.trialType == SwimTrialType.long 
                ? (possessesLongData ? userData.lapTimesLong[i] : []) 
                : (possessesShortData ? userData.lapTimesShort[i] : []),
            currentElapsedTime: widget.trialType == SwimTrialType.long 
                ? (possessesTimeData ? userData.millisecondsList[i] : 0) 
                : (possessesTimeShortData ? userData.millisecondsListShort[i] : 0),
            distanceSwum: widget.trialType == SwimTrialType.long 
                ? (possessesDistLong ? userData.distancesSwumLong[i] : 0) 
                : (possessesDistShort ? userData.distancesSwumShort[i] : 0),
            status: SwimmerStatus.resting,
          ),
        );
      } else {
        final matchIndex = _activeSwimmersInLane.indexWhere((s) => s.index == i);
        if (matchIndex != -1) {
          final current = _activeSwimmersInLane[matchIndex];
          
          final int freshRunningTime = widget.trialType == SwimTrialType.long
              ? (userData.millisecondsList.length > i ? userData.millisecondsList[i] : 0)
              : (userData.millisecondsListShort.length > i ? userData.millisecondsListShort[i] : 0);

          final int freshDistance = widget.trialType == SwimTrialType.long
              ? (userData.distancesSwumLong.length > i ? userData.distancesSwumLong[i] : 0)
              : (userData.distancesSwumShort.length > i ? userData.distancesSwumShort[i] : 0);

          if (current.name != userData.swimmerNames[i] || 
              current.currentElapsedTime != freshRunningTime ||
              current.distanceSwum != freshDistance) {
            setState(() {
              _activeSwimmersInLane[matchIndex] = SwimmerState(
                index: current.index,
                name: userData.swimmerNames[i], 
                lapTimes: current.lapTimes,
                currentElapsedTime: freshRunningTime, 
                distanceSwum: freshDistance,
                status: current.status,
              );
            });
          }
        }
      }
    }
  }

  int _getTargetDistance(UserData userData) {
    return widget.trialType == SwimTrialType.long 
        ? userData.distanceToSwimLong 
        : userData.distanceToSwimShort;
  }

  void _onLapPressed(int internalEntityIndex, UserData userData) {
  // 🚀 FIXED TYPO HERE: Properly chaining indexWhere to the active swimmer list array
  final listIndex = _activeSwimmersInLane.indexWhere((s) => s.index == internalEntityIndex);
  if (listIndex == -1) return;

  final currentSwimmer = _activeSwimmersInLane[listIndex];
  final int poolLength = userData.poolLength;
  final int targetDistance = _getTargetDistance(userData);

  if (currentSwimmer.distanceSwum >= targetDistance) return;

  // Fetch if the timer is currently running
  final bool isTimerRunning = widget.trialType == SwimTrialType.long
      ? userData.isTimerRunningLong[internalEntityIndex]
      : userData.isTimerRunningShort[internalEntityIndex];

  // If the coach has them paused and a time is already frozen, reject consecutive taps
  if (!isTimerRunning && _frozenDisplayTimes.containsKey(internalEntityIndex)) {
    return; 
  }

  final int capturedFreezeTime = currentSwimmer.currentElapsedTime;

  final updatedState = widget.processLapTap.execute(
    currentSwimmer: currentSwimmer,
    currentTimestampMs: capturedFreezeTime,
    poolLength: poolLength,
    targetDistance: targetDistance,
  );

  setState(() {
    _activeSwimmersInLane[listIndex] = updatedState;
    _uiHighlights[internalEntityIndex] = true;
    _frozenDisplayTimes[internalEntityIndex] = capturedFreezeTime;
  });

  if (widget.trialType == SwimTrialType.long) {
    userData.saveLapTimeLong(internalEntityIndex, updatedState.lapTimes.last);
    userData.incrementDistanceSwumLong(internalEntityIndex, poolLength * 2);
    if (updatedState.status == SwimmerStatus.completed) userData.stopTimer(internalEntityIndex);
  } else {
    userData.saveLapTimeShort(internalEntityIndex, updatedState.lapTimes.last);
    userData.incrementDistanceSwumShort(internalEntityIndex, poolLength * 2);
    if (updatedState.status == SwimmerStatus.completed) userData.stopTimerShort(internalEntityIndex);
  }

  // If the timer is actively running, clear the freeze view after 3 seconds normally.
  // If they are paused, leave it frozen so the coach can write down the final split!
  if (isTimerRunning) {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _uiHighlights[internalEntityIndex] = false;
          _frozenDisplayTimes.remove(internalEntityIndex); 
        });
      }
    });
  }
}

void _toggleSwimmerTimer(int internalEntityIndex, UserData userData, bool isRunning) {
  if (widget.trialType == SwimTrialType.long) {
    if (isRunning) {
      userData.stopTimer(internalEntityIndex);
    } else {
      // 🚀 RESUMING: Clear the frozen display immediately so it runs fresh
      setState(() {
        _frozenDisplayTimes.remove(internalEntityIndex);
        _uiHighlights[internalEntityIndex] = false;
      });
      userData.startTimer(internalEntityIndex);
    }
  } else {
    if (isRunning) {
      userData.stopTimerShort(internalEntityIndex);
    } else {
      // 🚀 RESUMING: Clear the frozen display immediately
      setState(() {
        _frozenDisplayTimes.remove(internalEntityIndex);
        _uiHighlights[internalEntityIndex] = false;
      });
      userData.startTimerShort(internalEntityIndex);
    }
  }

    
    final listIndex = _activeSwimmersInLane.indexWhere((s) => s.index == internalEntityIndex);
    if (listIndex != -1 && _activeSwimmersInLane[listIndex].status == SwimmerStatus.resting) {
      setState(() {
        _activeSwimmersInLane[listIndex] = SwimmerState(
          index: _activeSwimmersInLane[listIndex].index,
          name: _activeSwimmersInLane[listIndex].name,
          lapTimes: _activeSwimmersInLane[listIndex].lapTimes,
          currentElapsedTime: _activeSwimmersInLane[listIndex].currentElapsedTime, 
          distanceSwum: _activeSwimmersInLane[listIndex].distanceSwum,
          status: SwimmerStatus.active, 
        );
      });
    }
  }

  void _resetSwimmerTimer(int internalEntityIndex, UserData userData) {
    setState(() {
      final listIndex = _activeSwimmersInLane.indexWhere((s) => s.index == internalEntityIndex);
      if (listIndex != -1) {
        _activeSwimmersInLane[listIndex] = SwimmerState(
          index: _activeSwimmersInLane[listIndex].index,
          name: _activeSwimmersInLane[listIndex].name,
          lapTimes: const [],
          currentElapsedTime: 0, 
          distanceSwum: 0,
          status: SwimmerStatus.resting,
        );
      }
      _uiHighlights[internalEntityIndex] = false;
      _frozenDisplayTimes.remove(internalEntityIndex); 
    });

    if (widget.trialType == SwimTrialType.long) {
      userData.resetTimerLong(internalEntityIndex); 
    } else {
      userData.resetTimerShort(internalEntityIndex);
    }
  }

  void _handleUiListReorder(int oldIndex, int newIndex) {
    setState(() {
      _activeSwimmersInLane = widget.reorderSwimmers.execute(
        _activeSwimmersInLane,
        oldIndex,
        newIndex,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    final userData = Provider.of<UserData>(context);
    final targetDistance = _getTargetDistance(userData);
    final currentUnit = MeasurementUnit.fromString(userData.selectedUnit ?? 'meters');
    
    final int requiredLengths = (userData.poolLength > 0 && targetDistance > 0)
        ? (targetDistance ~/ userData.poolLength)
        : 0;

    return Scaffold(
      appBar: AppBar(title: Text('${widget.trialType.displayName} - Lane Tracking')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text(
              'Pool: ${userData.poolLength}${currentUnit.symbol} | Target: $targetDistance${currentUnit.symbol} | $requiredLengths Lengths',
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.mutedLabel),
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              buildDefaultDragHandles: false, 
              itemCount: _activeSwimmersInLane.length,
              onReorder: _handleUiListReorder,
              itemBuilder: (context, index) {
                final swimmer = _activeSwimmersInLane[index];

                final bool isTimerRunning = widget.trialType == SwimTrialType.long
                    ? userData.isTimerRunningLong[swimmer.index]
                    : userData.isTimerRunningShort[swimmer.index];

                final double completionProgress = targetDistance > 0
                    ? (swimmer.distanceSwum / targetDistance) * 100.0
                    : 0.0;

                final bool isLapTriggerActive = (isTimerRunning || swimmer.status == SwimmerStatus.active) 
                    && (swimmer.distanceSwum < targetDistance);

                final bool isTimeFrozen = _frozenDisplayTimes.containsKey(swimmer.index);

                return SwimmerTelemetryCard(
                  key: ValueKey('swimmer_key_${swimmer.index}'),
                  swimmer: swimmer,
                  completionProgress: swimmer.status == SwimmerStatus.resting ? 0.0 : completionProgress,
                  currentUnit: currentUnit,
                  isTimerRunning: isTimerRunning,
                  frozenDisplayTime: _frozenDisplayTimes[swimmer.index],
                  isTimeFrozen: isTimeFrozen, 
                  dragIndex: index,
                  isLapTriggerActive: isLapTriggerActive, 
                  onResetDoubleTap: () => _resetSwimmerTimer(swimmer.index, userData),
                  onPlayPausePressed: () => _toggleSwimmerTimer(swimmer.index, userData, isTimerRunning),
                  onLapPressed: () => _onLapPressed(swimmer.index, userData),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
// 🚀 ALL OBSOLETE STATISTIC DUPLICATE WIDGETS SUCCESSFULLY PURGED FROM THIS FOOTER BOUNDARY