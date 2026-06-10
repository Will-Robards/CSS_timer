import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_data.dart';
import '../../domain/entities/swim_trial_type.dart';
import '../../domain/entities/swimmer_state.dart';
import '../../domain/entities/pool_config.dart'; // Imperial/Metric enum contract lookup
import '../../domain/usecases/process_lap_tap.dart';
import '../../domain/usecases/reorder_swimmers.dart';
import '../widgets/distance_swum_display.dart';   // Our rescued component boundary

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
    
    // CRAFTSMAN FIX: Corrected compile-time comparison error from '-index' to '-1'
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
    
    // Map data concretion string into our clean architectural value enum
    final currentUnit = MeasurementUnit.fromString(userData.selectedUnit ?? 'meters');

    return Scaffold(
      appBar: AppBar(title: Text('${widget.trialType.displayName} - Lane View')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text(
              'Pool: ${userData.poolLength}${currentUnit.symbol} | Target: ${targetDistance}${currentUnit.symbol} | Drag handle to reorder order-of-swim',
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
                
                return Card(
                  key: ValueKey('swimmer_key_${swimmer.index}'), 
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        ReorderableDragStartListener(
                          index: index,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.0),
                            child: Icon(Icons.drag_handle, color: Colors.grey),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              swimmer.name,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            // CHANGED: Removed raw hardcoded distance tracking segment out of subtitle string
                            Text(
                              'Laps Completed: ${swimmer.lapTimes.length}',
                              style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                            ),
                          ],
                        ),
                        const Spacer(),
                        
                        // ADDED: Re-introduced your clean visual card display right into the layout pipeline flow
                        DistanceSwumDisplay(
                          distance: swimmer.distanceSwum,
                          unit: currentUnit,
                        ),
                        const SizedBox(width: 12),
                        
                        ElevatedButton(
                          onPressed: swimmer.distanceSwum < targetDistance 
                              ? () => _onLapPressed(swimmer.index, userData) 
                              : null,
                          child: const Text('Lap'),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _getBorderColor(swimmer.index, swimmer.distanceSwum, targetDistance),
                          ),
                        )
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
