import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_data.dart';
import '../../domain/entities/swim_trial_type.dart';
import '../../domain/entities/swimmer_state.dart';
import '../../domain/entities/pool_config.dart';
import '../../domain/usecases/process_lap_tap.dart';
import '../../domain/usecases/reorder_swimmers.dart';
import '../widgets/distance_swum_display.dart';
import '../widgets/lap_progress_indicator.dart'; // Our purified custom painter asset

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

class _UnifiedTimerScreenState extends State<UnifiedTimerScreen> {
  List<SwimmerState> _activeSwimmersInLane = [];
  final Map<int, bool> _uiHighlights = {};
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final userData = Provider.of<UserData>(context);
      _activeSwimmersInLane = List.generate(userData.swimmerNames.length, (i) {
        return SwimmerState(
          index: i,
          name: userData.swimmerNames[i],
          lapTimes: widget.trialType == SwimTrialType.long ? userData.lapTimesLong[i] : userData.lapTimesShort[i],
          currentElapsedTime: widget.trialType == SwimTrialType.long ? userData.millisecondsList[i] : userData.millisecondsListShort[i],
          distanceSwum: widget.trialType == SwimTrialType.long ? userData.distancesSwumLong[i] : userData.distancesSwumShort[i],
        );
      });
      _isInitialized = true;
    }
  }

  int _getTargetDistance(UserData userData) {
    return widget.trialType == SwimTrialType.long 
        ? userData.distanceToSwimLong 
        : userData.distanceToSwimShort;
  }

  void _onLapPressed(int internalEntityIndex, UserData userData) {
    final listIndex = _activeSwimmersInLane.indexWhere((s) => s.index == internalEntityIndex);
    if (listIndex == -1) return;

    final currentSwimmer = _activeSwimmersInLane[listIndex];
    final int poolLength = userData.poolLength;
    final int targetDistance = _getTargetDistance(userData);

    final updatedState = widget.processLapTap.execute(
      currentSwimmer: currentSwimmer,
      currentTimestampMs: currentSwimmer.currentElapsedTime,
      poolLength: poolLength,
      targetDistance: targetDistance,
    );

    setState(() {
      _activeSwimmersInLane[listIndex] = updatedState;
      _uiHighlights[internalEntityIndex] = true;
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

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _uiHighlights[internalEntityIndex] = false);
    });
  }

  /// High-Level Operation: Starts or Stops a specific swimmer's stopwatch track
  void _toggleSwimmerTimer(int internalEntityIndex, UserData userData, bool isRunning) {
    if (widget.trialType == SwimTrialType.long) {
      if (isRunning) {
        userData.stopTimer(internalEntityIndex);
      } else {
        userData.startTimer(internalEntityIndex);
      }
    } else {
      if (isRunning) {
        userData.stopTimerShort(internalEntityIndex);
      } else {
        userData.startTimerShort(internalEntityIndex);
      }
    }
  }

  /// High-Level Operation: Reinitialises a specific swimmer's timeline variables
  void _resetSwimmerTimer(int internalEntityIndex, UserData userData) {
    setState(() {
      final listIndex = _activeSwimmersInLane.indexWhere((s) => s.index == internalEntityIndex);
      if (listIndex != -1) {
        _activeSwimmersInLane[listIndex] = _activeSwimmersInLane[listIndex].copyWith(
          lapTimes: [],
          distanceSwum: 0,
          status: SwimmerStatus.resting,
        );
      }
      _uiHighlights[internalEntityIndex] = false;
    });

    // Invoke infrastructure cleanup routines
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

  Color _getBorderColor(int internalEntityIndex, int distance, int targetDistance) {
    if (distance >= targetDistance) return Colors.red;
    if (_uiHighlights[internalEntityIndex] == true) return Colors.green;
    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context);
    final targetDistance = _getTargetDistance(userData);
    final currentUnit = MeasurementUnit.fromString(userData.selectedUnit ?? 'meters');

    return Scaffold(
      appBar: AppBar(title: Text('${widget.trialType.displayName} - Lane Tracking')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text(
              'Pool: ${userData.poolLength}${currentUnit.symbol} | Target: ${targetDistance}${currentUnit.symbol} | Drag handle to adjust lane order',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              buildDefaultDragHandles: false, 
              itemCount: _activeSwimmersInLane.length,
              onReorder: _handleUiListReorder,
              itemBuilder: (context, index) {
                final swimmer = _activeSwimmersInLane[index];
                
                // Read execution state flags cleanly out of our data architecture layer
                final bool isTimerRunning = widget.trialType == SwimTrialType.long
                    ? userData.isTimerRunningLong[swimmer.index]
                    : userData.isTimerRunningShort[swimmer.index];

                // Compute progress arc ratio [0.0 - 100.0]
                final double completionProgress = targetDistance > 0
                    ? (swimmer.distanceSwum / targetDistance) * 100.0
                    : 0.0;

                return Card(
                  key: ValueKey('swimmer_key_${swimmer.index}'), 
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
                    child: Row(
                      children: [
                        ReorderableDragStartListener(
                          index: index,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.0),
                            child: Icon(Icons.drag_handle, color: Colors.grey),
                          ),
                        ),
                        
                        // Live geometric progress wheel wrapping around the athlete lane number index
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            LapProgressIndicator(
                              progressPercentage: completionProgress,
                              strokeWidth: 3.0,
                              indicatorColour: _getBorderColor(swimmer.index, swimmer.distanceSwum, targetDistance),
                            ),
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.blue.withOpacity(0.1),
                              child: Text('${swimmer.index + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                swimmer.name,
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Laps: ${swimmer.lapTimes.length}',
                                style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                              ),
                            ],
                          ),
                        ),

                        DistanceSwumDisplay(
                          distance: swimmer.distanceSwum,
                          unit: currentUnit,
                        ),
                        const SizedBox(width: 6),
                        
                        // Pure State-Driven Play/Pause Toggle IconButton
                        IconButton(
                          icon: Icon(isTimerRunning ? Icons.pause_circle_filled : Icons.play_circle_fill),
                          iconSize: 32,
                          color: isTimerRunning ? Colors.orange : Colors.green,
                          onPressed: swimmer.distanceSwum < targetDistance 
                              ? () => _toggleSwimmerTimer(swimmer.index, userData, isTimerRunning)
                              : null,
                        ),

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            minimumSize: Size.zero,
                          ),
                          onPressed: isTimerRunning && swimmer.distanceSwum < targetDistance 
                              ? () => _onLapPressed(swimmer.index, userData) 
                              : null,
                          child: const Text('Lap'),
                        ),

                        // Pure Functional Reset IconButton replacing the redundant reset_button file
                        IconButton(
                          icon: const Icon(Icons.refresh, size: 20),
                          color: Colors.redAccent,
                          tooltip: 'Reset Swimmer Track',
                          onPressed: () => _resetSwimmerTimer(swimmer.index, userData),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
