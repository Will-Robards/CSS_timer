import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_data.dart';
import '../../domain/entities/swim_trial_type.dart';
import '../../domain/entities/swimmer_state.dart';
import '../../domain/usecases/process_lap_tap.dart';

class UnifiedTimerScreen extends StatefulWidget {
  final SwimTrialType trialType;
  final ProcessLapTap processLapTap;

  const UnifiedTimerScreen({
    super.key,
    required this.trialType,
    this.processLapTap = const ProcessLapTap(),
  });

  @override
  State<UnifiedTimerScreen> createState() => _UnifiedTimerScreenState();
}

class _UnifiedTimerScreenState extends State<UnifiedTimerScreen> {
  // Local transient UI visual layout tracking
  final Map<int, bool> _uiHighlights = {};

  int _getTargetDistance(UserData userData) {
    return widget.trialType == SwimTrialType.long 
        ? userData.distanceToSwimLong 
        : userData.distanceToSwimShort;
  }

  void _onLapPressed(int index, UserData userData) {
    final int poolLength = userData.poolLength;
    final int targetDistance = _getTargetDistance(userData);
    
    // Abstracted Domain mapping out of UI logic
    final currentSwimmer = SwimmerState(
      index: index,
      name: userData.swimmerNames[index],
      lapTimes: widget.trialType == SwimTrialType.long ? userData.lapTimesLong[index] : userData.lapTimesShort[index],
      currentElapsedTime: widget.trialType == SwimTrialType.long ? userData.millisecondsList[index] : userData.millisecondsListShort[index],
      distanceSwum: widget.trialType == SwimTrialType.long ? userData.distancesSwumLong[index] : userData.distancesSwumShort[index],
    );

    final updatedState = widget.processLapTap.execute(
      currentSwimmer: currentSwimmer,
      currentTimestampMs: currentSwimmer.currentElapsedTime,
      poolLength: poolLength,
      targetDistance: targetDistance,
    );

    // Save back to state model repository safely
    setState(() => _uiHighlights[index] = true);
    if (widget.trialType == SwimTrialType.long) {
      userData.saveLapTimeLong(index, updatedState.lapTimes.last);
      userData.incrementDistanceSwumLong(index, poolLength * 2);
      if (updatedState.status == SwimmerStatus.completed) {
        userData.stopTimer(index);
      }
    } else {
      userData.saveLapTimeShort(index, updatedState.lapTimes.last);
      userData.incrementDistanceSwumShort(index, poolLength * 2);
      if (updatedState.status == SwimmerStatus.completed) {
        userData.stopTimerShort(index);
      }
    }

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _uiHighlights[index] = false);
    });
  }

  Color _getBorderColor(int index, UserData userData, int targetDistance) {
    final distance = widget.trialType == SwimTrialType.long 
        ? userData.distancesSwumLong[index] 
        : userData.distancesSwumShort[index];

    if (distance >= targetDistance) return Colors.red;
    if (_uiHighlights[index] == true) return Colors.green;
    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context);
    final targetDistance = _getTargetDistance(userData);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.trialType.displayName),
      ),
      body: Column(
        children: [
          _buildHeaderMetaData(userData),
          Expanded(
            child: ListView.builder(
              itemCount: userData.swimmerNames.length,
              itemBuilder: (context, index) {
                final name = userData.swimmerNames[index];
                final distance = widget.trialType == SwimTrialType.long 
                    ? userData.distancesSwumLong[index] 
                    : userData.distancesSwumShort[index];
                
                return ListTile(
                  title: Row(
                    children: [
                      Text(name),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: distance < targetDistance ? () => _onLapPressed(index, userData) : null,
                        child: Text('Lap (${distance}m)'),
                      ),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _getBorderColor(index, userData, targetDistance),
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderMetaData(UserData userData) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        'Pool Context: ${userData.poolLength}${userData.selectedUnit ?? 'm'} | Target: ${_getTargetDistance(userData)}m',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}
