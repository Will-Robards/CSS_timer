import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../infrastructure/data_providers/user_data.dart'; 
import '../../domain/entities/swim_trial_type.dart';
import '../../domain/entities/swimmer_state.dart';
import '../../domain/entities/pool_config.dart';
import '../../domain/usecases/process_lap_tap.dart';
import '../../domain/usecases/reorder_swimmers.dart';
import '../widgets/swimmer_telemetry_card.dart'; 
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

  // ✅ FIXED: The mounting bracket is restored. The chassis now instantiates its engine room.
  @override
  State<UnifiedTimerScreen> createState() => _UnifiedTimerScreenState();
}

// The Active Engine Room: This handles the keeping-alive behaviour and links up the data channels
class _UnifiedTimerScreenState extends State<UnifiedTimerScreen> with AutomaticKeepAliveClientMixin {
  
  @override
  bool get wantKeepAlive => true;

  int _getTargetDistance(UserData userData) {
    return widget.trialType == SwimTrialType.long 
        ? userData.distanceToSwimLong 
        : userData.distanceToSwimShort;
  }

  void _onLapPressed(int internalEntityIndex, UserData userData) {
    final swimmers = widget.trialType == SwimTrialType.long 
        ? userData.longSwimmers 
        : userData.shortSwimmers;

    final listIndex = swimmers.indexWhere((s) => s.index == internalEntityIndex);
    if (listIndex == -1) return;

    final currentSwimmer = swimmers[listIndex];
    final String swimmerName = currentSwimmer.name; 
    final int poolLength = userData.poolLength;
    final int targetDistance = _getTargetDistance(userData);

    if (currentSwimmer.distanceSwum >= targetDistance) return;

    final bool isTimerRunning = widget.trialType == SwimTrialType.long
        ? userData.isTimerRunningLong[internalEntityIndex]
        : userData.isTimerRunningShort[internalEntityIndex];

    if (!isTimerRunning && userData.frozenDisplayTimes.containsKey(swimmerName)) {
      return; 
    }

    final int capturedFreezeTime = currentSwimmer.currentElapsedTime;

    final updatedState = widget.processLapTap.execute(
      currentSwimmer: currentSwimmer,
      currentTimestampMs: capturedFreezeTime,
      poolLength: poolLength,
      targetDistance: targetDistance,
    );

    // Command passed downstream to the global state repository
    userData.freezeSwimmerTime(swimmerName, capturedFreezeTime);

    if (widget.trialType == SwimTrialType.long) {
      userData.updateLongSwimmerState(internalEntityIndex, updatedState);
      if (updatedState.status == SwimmerStatus.completed) {
        userData.stopTimer(internalEntityIndex);
      }
    } else {
      userData.updateShortSwimmerState(internalEntityIndex, updatedState);
      if (updatedState.status == SwimmerStatus.completed) {
        userData.stopTimerShort(internalEntityIndex);
      }
    }

    if (isTimerRunning) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          userData.clearSwimmerFreeze(swimmerName);
        }
      });
    }
  }

  void _toggleSwimmerTimer(int internalEntityIndex, UserData userData, bool isRunning, String swimmerName) {
    if (widget.trialType == SwimTrialType.long) {
      if (isRunning) {
        userData.stopTimer(internalEntityIndex);
      } else {
        userData.clearSwimmerFreeze(swimmerName);
        userData.startTimer(internalEntityIndex);
      }
    } else {
      if (isRunning) {
        userData.stopTimerShort(internalEntityIndex);
      } else {
        userData.clearSwimmerFreeze(swimmerName);
        userData.startTimerShort(internalEntityIndex);
      }
    }
  }

  void _resetSwimmerTimer(int internalEntityIndex, UserData userData, String swimmerName) {
    userData.clearSwimmerFreeze(swimmerName);

    if (widget.trialType == SwimTrialType.long) {
      userData.resetTimerLong(internalEntityIndex); 
    } else {
      userData.resetTimerShort(internalEntityIndex);
    }
  }

  void _handleUiListReorder(int oldIndex, int newIndex, UserData userData) {
    final updatedNames = List<String>.from(userData.swimmerNames);
    
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    
    final String movedName = updatedNames.removeAt(oldIndex);
    updatedNames.insert(newIndex, movedName);
    
    userData.saveData(updatedNames, updatedNames.length);
  }

  // ✅ FIXED: The build method is now correctly situated inside the active State class layer.
  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    final userData = Provider.of<UserData>(context, listen: true);
    final targetDistance = _getTargetDistance(userData);
    final currentUnit = MeasurementUnit.fromString(userData.selectedUnit ?? 'meters');
    
    final List<SwimmerState> swimmers = widget.trialType == SwimTrialType.long 
        ? userData.longSwimmers 
        : userData.shortSwimmers;
    
    final int requiredLengths = (userData.poolLength > 0 && targetDistance > 0)
        ? (targetDistance ~/ userData.poolLength)
        : 0;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 42.0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.switchBackgroundUnselected.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            'Pool: ${userData.poolLength}${currentUnit.symbol}  |  Target: $targetDistance${currentUnit.symbol}  |  $requiredLengths Lengths',
            style: const TextStyle(
              fontSize: 12, 
              fontWeight: FontWeight.bold, 
              color: AppColors.mutedLabel,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ReorderableListView.builder(
              buildDefaultDragHandles: false, 
              itemCount: swimmers.length,
              onReorder: (oldIdx, newIdx) => _handleUiListReorder(oldIdx, newIdx, userData),
              itemBuilder: (context, index) {
                final swimmer = swimmers[index];
                final String swimmerName = swimmer.name;

                // ✅ FIXED: Query using swimmer.index (the internal entity mapping) 
                // instead of the compressed layout row position!
                final bool isTimerRunning = widget.trialType == SwimTrialType.long
                    ? userData.isTimerRunningLong[swimmer.index]
                    : userData.isTimerRunningShort[swimmer.index];

                final double completionProgress = targetDistance > 0
                    ? (swimmer.distanceSwum / targetDistance) * 100.0
                    : 0.0;

                final bool isLapTriggerActive = (isTimerRunning || swimmer.status == SwimmerStatus.active) 
                    && (swimmer.distanceSwum < targetDistance);

                final bool isTimeFrozen = userData.frozenDisplayTimes.containsKey(swimmerName);

                return SwimmerTelemetryCard(
                  key: ValueKey('swimmer_lane_${swimmer.index}_key_$swimmerName'),
                  swimmer: swimmer,
                  completionProgress: swimmer.status == SwimmerStatus.resting ? 0.0 : completionProgress,
                  currentUnit: currentUnit,
                  isTimerRunning: isTimerRunning,
                  frozenDisplayTime: userData.frozenDisplayTimes[swimmerName],
                  isTimeFrozen: isTimeFrozen, 
                  dragIndex: index,
                  isLapTriggerActive: isLapTriggerActive, 
                  onResetDoubleTap: () => _resetSwimmerTimer(swimmer.index, userData, swimmerName),
                  onPlayPausePressed: () => _toggleSwimmerTimer(swimmer.index, userData, isTimerRunning, swimmerName),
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