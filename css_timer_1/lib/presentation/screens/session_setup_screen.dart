import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../infrastructure/data_providers/user_data.dart';
import '../../domain/entities/pool_config.dart';
import '../../domain/entities/session_config.dart';
import '../theme/app_colors.dart'; // INJECTED: Centralised design tokens system

enum PoolLengthMode { standard25, standard50, custom }
enum DistanceInputMode { preset, custom }

class SessionSetupScreen extends StatefulWidget {
  const SessionSetupScreen({super.key});

  @override
  State<SessionSetupScreen> createState() => _SessionSetupScreenState();
}

class _SessionSetupScreenState extends State<SessionSetupScreen> {
  late TextEditingController _poolLengthController;
  late TextEditingController _distanceLongController;
  late TextEditingController _distanceShortController;
  
  late SessionConfig _config;
  late PoolLengthMode _poolMode;
  
  DistanceInputMode _longInputMode = DistanceInputMode.preset;
  DistanceInputMode _shortInputMode = DistanceInputMode.preset;

  @override
  void initState() {
    super.initState();
    final userData = Provider.of<UserData>(context, listen: false);
    
    _config = SessionConfig(
      poolLength: userData.poolLength,
      unit: MeasurementUnit.fromString(userData.selectedUnit ?? 'meters'),
      distanceLong: userData.distanceToSwimLong,
      distanceShort: userData.distanceToSwimShort,
    );

    if (_config.poolLength == 25 && _config.unit == MeasurementUnit.meters) {
      _poolMode = PoolLengthMode.standard25;
    } else if (_config.poolLength == 50 && _config.unit == MeasurementUnit.meters) {
      _poolMode = PoolLengthMode.standard50;
    } else {
      _poolMode = PoolLengthMode.custom;
    }

    _poolLengthController = TextEditingController(text: _config.poolLength.toString());
    _distanceLongController = TextEditingController(text: _config.distanceLong.toString());
    _distanceShortController = TextEditingController(text: _config.distanceShort.toString());
  }

  @override
  void dispose() {
    _poolLengthController.dispose();
    _distanceLongController.dispose();
    _distanceShortController.dispose();
    super.dispose();
  }

  bool _isValidMultiple(int distance) {
    final int singleLength = _config.poolLength;
    if (singleLength <= 0 || distance <= 0) return false;
    return distance % singleLength == 0;
  }
  
  void _syncStateToProvider(SessionConfig updatedConfig) {
    final userData = Provider.of<UserData>(context, listen: false);
    userData.updatePoolLength(updatedConfig.poolLength);
    userData.updateSelectedUnit(updatedConfig.unit.name);
    userData.distanceToSwimLong = updatedConfig.distanceLong;
    userData.distanceToSwimShort = updatedConfig.distanceShort;
  }

  void _handlePoolModeSelection(PoolLengthMode mode) {
    setState(() {
      _poolMode = mode;
      if (mode == PoolLengthMode.standard25) {
        _config = _config.copyWith(poolLength: 25, unit: MeasurementUnit.meters);
        _poolLengthController.text = '25';
      } else if (mode == PoolLengthMode.standard50) {
        _config = _config.copyWith(poolLength: 50, unit: MeasurementUnit.meters);
        _poolLengthController.text = '50';
      }
    });
    _syncStateToProvider(_config);
  }

  void _updatePoolLength(int length) {
    setState(() {
      _config = _config.copyWith(poolLength: length);
    });
    _syncStateToProvider(_config);
  }

  void _updateLongDistance(int distance, {bool isManualType = false}) {
    setState(() {
      _config = _config.copyWith(distanceLong: distance);
      if (!isManualType) {
        _distanceLongController.text = distance.toString();
      }
      
      if (_config.distanceShort >= distance) {
        int defaultShort = distance ~/ 4;
        if (defaultShort == 0) defaultShort = _config.poolLength;
        _config = _config.copyWith(distanceShort: defaultShort);
        _distanceShortController.text = defaultShort.toString();
      }
    });
    _syncStateToProvider(_config);
  }

  void _updateShortDistance(int distance, {bool isManualType = false}) {
    if (distance >= _config.distanceLong && !isManualType) return; 
    
    setState(() {
      _config = _config.copyWith(distanceShort: distance);
      if (!isManualType) {
        _distanceShortController.text = distance.toString();
      }
    });
    _syncStateToProvider(_config);
  }

  @override
  Widget build(BuildContext context) {
    final double horizontalMargin = MediaQuery.of(context).size.width > 600 ? 24.0 : 16.0;

    final ThemeData theme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.scaffoldBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.coreAccentBlue,
        primary: AppColors.coreAccentBlue,
        surface: AppColors.cardHousing,
      ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: AppColors.structuralText),
      ),
      chipTheme: const ChipThemeData(
        checkmarkColor: AppColors.textSelected, // FIXED: High contrast white tick configuration
      ),
    );

    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Session Setup', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: AppColors.cardHousing,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: horizontalMargin, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // CARD 1: Physical Pool Environment Configuration Card
              Card(
                color: AppColors.cardHousing,
                elevation: 0.5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '1. Pool Length',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A202C)),
                      ),
                      const SizedBox(height: 16),
                      
                      Row(
                        children: [
                          Expanded(child: _buildIndividualModeButton('Custom', PoolLengthMode.custom)),
                          const SizedBox(width: 8),
                          Expanded(child: _buildIndividualModeButton('25m', PoolLengthMode.standard25)),
                          const SizedBox(width: 8),
                          Expanded(child: _buildIndividualModeButton('50m', PoolLengthMode.standard50)),
                        ],
                      ),
                      
                      if (_poolMode == PoolLengthMode.custom) ...[
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 4,
                              child: SizedBox(
                                height: 56, 
                                child: TextField(
                                  controller: _poolLengthController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Length',
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                                  ),
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                  onChanged: (val) => _updatePoolLength(int.tryParse(val) ?? 0), 
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 6,
                              child: Container(
                                height: 56, 
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppColors.borderUnselected),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: MeasurementUnit.values.map((unit) {
                                    final bool isSelected = _config.unit == unit;
                                    final bool isLast = unit == MeasurementUnit.values.last;
                                    return Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() { 
                                            _config = _config.copyWith(unit: unit); 
                                          });
                                          _syncStateToProvider(_config);
                                        },
                                        child: Container(
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: isSelected ? AppColors.switchBackgroundSelected : AppColors.switchBackgroundUnselected,
                                            borderRadius: BorderRadius.horizontal(
                                              left: unit == MeasurementUnit.values.first ? const Radius.circular(7) : Radius.zero,
                                              right: isLast ? const Radius.circular(7) : Radius.zero,
                                            ),
                                          ),
                                          child: Text(
                                            unit.name.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                              color: isSelected ? AppColors.textSelected : AppColors.mutedLabel,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
                
              const SizedBox(height: 16), 

              // CARD 2: Target CSS Trial Distances
              Card(
                color: AppColors.cardHousing,
                elevation: 0.5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0), 
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '2. CSS trail distances',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A202C)),
                      ),
                      const SizedBox(height: 16),
                      
                      // --- LONG SWIM SECTOR ---
                      _buildDistanceHeader('Long Swim Target Distance', _config.distanceLong),
                      _buildMultiplesRow(isLongTrack: true),
                      if (_longInputMode == DistanceInputMode.custom) ...[
                        const SizedBox(height: 12),
                        _buildValidatedTextField(
                          controller: _distanceLongController,
                          label: 'Custom Long Swim Distance (${_config.unit.symbol})',
                          value: _config.distanceLong,
                          onChanged: (val) => _updateLongDistance(int.tryParse(val) ?? 0, isManualType: true),
                        ),
                      ],
                      
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: Divider(color: Color(0xFFE2E8F0)),
                      ),
                      
                      // --- SHORT SWIM SECTOR ---
                      _buildDistanceHeader('Short Swim Target Distance', _config.distanceShort),
                      _buildMultiplesRow(isLongTrack: false),
                      if (_shortInputMode == DistanceInputMode.custom) ...[
                        const SizedBox(height: 12),
                        _buildValidatedTextField(
                          controller: _distanceShortController,
                          label: 'Custom Short Swim Distance (${_config.unit.symbol})',
                          value: _config.distanceShort,
                          onChanged: (val) => _updateShortDistance(int.tryParse(val) ?? 0, isManualType: true),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDistanceHeader(String label, int currentDistance) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.mutedLabel)),
          Text('$currentDistance${_config.unit.symbol}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.coreAccentBlue)),
        ],
      ),
    );
  }

  Widget _buildValidatedTextField({
    required TextEditingController controller,
    required String label,
    required int value,
    required ValueChanged<String> onChanged,
  }) {
    final bool isValid = _isValidMultiple(value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 56,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: isValid ? AppColors.borderUnselected : AppColors.criticalErrorAlert, 
                  width: isValid ? 1.0 : 2.0,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: isValid ? AppColors.coreAccentBlue : AppColors.criticalErrorAlert, 
                  width: 2.0,
                ),
              ),
              labelStyle: TextStyle(color: isValid ? null : AppColors.criticalErrorAlert),
              suffixIcon: isValid ? null : const Icon(Icons.error_outline, color: AppColors.criticalErrorAlert),
            ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: onChanged,
          ),
        ),
        if (!isValid)
          Padding(
            padding: const EdgeInsets.only(top: 4.0, left: 12.0),
            child: Text(
              'Distance must be a multiple of single lengths (${_config.poolLength}${_config.unit.symbol})',
              style: const TextStyle(color: AppColors.criticalErrorAlert, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
      ],
    );
  }

  Widget _buildIndividualModeButton(String label, PoolLengthMode mode) {
    final bool isSelected = _poolMode == mode;
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          // FIXED: Switched from plain white to a solid, structured unselected housing
          backgroundColor: isSelected ? AppColors.switchBackgroundSelected : AppColors.switchBackgroundUnselected,
          side: BorderSide(
            color: isSelected ? AppColors.switchBackgroundSelected : AppColors.borderUnselected,
            width: isSelected ? 2.0 : 1.0,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () => _handlePoolModeSelection(mode),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppColors.textSelected : AppColors.mutedLabel,
          ),
        ),
      ),
    );
  }

  Widget _buildMultiplesRow({required bool isLongTrack}) {
    final int base = _config.poolLength;
    if (base <= 0) return const SizedBox.shrink();

    final List<int> multiples = List.generate(8, (i) => (base * 2) * (i + 1));
    final DistanceInputMode activeMode = isLongTrack ? _longInputMode : _shortInputMode;

    return Wrap(
      spacing: 8.0,      
      runSpacing: 8.0,   
      children: [
        ChoiceChip(
          label: const SizedBox(
            width: 54,
            child: Text('Custom', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          selected: activeMode == DistanceInputMode.custom,
          // FIXED: Enforced crisp solid unselected values
          selectedColor: AppColors.switchBackgroundSelected,
          backgroundColor: AppColors.switchBackgroundUnselected,
          labelStyle: TextStyle(color: activeMode == DistanceInputMode.custom ? AppColors.textSelected : AppColors.structuralText),
          side: BorderSide(color: activeMode == DistanceInputMode.custom ? AppColors.switchBackgroundSelected : AppColors.borderUnselected),
          onSelected: (_) {
            setState(() {
              if (isLongTrack) {
                _longInputMode = DistanceInputMode.custom;
              } else {
                _shortInputMode = DistanceInputMode.custom;
              }
            });
          },
        ),

        ...multiples.map((distance) {
          bool isValidPreset = true;
          if (!isLongTrack) {
            isValidPreset = distance < _config.distanceLong;
          }

          final bool isSelected = activeMode == DistanceInputMode.preset && 
              (isLongTrack ? _config.distanceLong == distance : _config.distanceShort == distance);

          final bool isStandardBenchmark = _config.unit == MeasurementUnit.meters && (
              (isLongTrack && distance == 400) || (!isLongTrack && distance == 200)
          );

          return ChoiceChip(
            label: SizedBox(
              width: 54, 
              child: Text(
                '$distance${_config.unit.symbol}',
                textAlign: TextAlign.center,
              ),
            ),
            labelStyle: TextStyle(
              fontWeight: isSelected || isStandardBenchmark ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppColors.textSelected : (isStandardBenchmark ? AppColors.coreAccentBlue : AppColors.structuralText),
            ),
            selected: isSelected,
            // FIXED: Eliminated all transparency to lock in the 30% structural rule
            selectedColor: AppColors.switchBackgroundSelected,
            backgroundColor: AppColors.switchBackgroundUnselected,
            side: isSelected 
                ? const BorderSide(color: AppColors.switchBackgroundSelected, width: 2.0)
                : (isStandardBenchmark ? const BorderSide(color: AppColors.coreAccentBlue, width: 1.5) : BorderSide(color: AppColors.borderUnselected)),
            onSelected: isValidPreset ? (_) {
              setState(() {
                if (isLongTrack) {
                  _longInputMode = DistanceInputMode.preset;
                  _updateLongDistance(distance);
                } else {
                  _shortInputMode = DistanceInputMode.preset;
                  _updateShortDistance(distance);
                }
              });
            } : null, 
          );
        }),
      ],
    );
  }
}