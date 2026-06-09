import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/user_data.dart'; // Retained transiently for infrastructure state mapping
import '../../domain/entities/pool_config.dart';
import '../../domain/entities/session_config.dart';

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

  @override
  void initState() {
    super.initState();
    final userData = Provider.of<UserData>(context, listen: false);
    
    // Extract current initial state from data store into clean domain entity
    _config = SessionConfig(
      poolLength: userData.poolLength,
      unit: MeasurementUnit.fromString(userData.selectedUnit ?? 'meters'),
      distanceLong: userData.distanceToSwimLong,
      distanceShort: userData.distanceToSwimShort,
    );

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
  
  void _onPoolLengthChanged(String value) {
    final parsedLength = int.tryParse(value) ?? 0;
    
    setState(() {
      // The entity encapsulates all rounding, snapping, and boundary invariant policies!
      _config = _config.updatePoolLength(parsedLength);
    });
  }
  
  void _saveAndProceed(UserData userData) {
    if (!_config.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Invalid Config! Ensure distances match your pool length intervals and Long Distance exceeds Short Distance.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Write state cleanly through infrastructure properties safely
    userData.updatePoolLength(_config.poolLength);
    userData.updateSelectedUnit(_config.unit.name);
    
    // Dynamically adjust operational model distances safely 
    userData.distanceToSwimLong = _config.distanceLong;
    userData.distanceToSwimShort = _config.distanceShort;

    // Transition smoothly along the wizard pipeline to active athlete roster creation
    Navigator.of(context).pushNamed('/user_details');
  }

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Session Initialisation')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '1. Configure Physical Pool Environment',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _poolLengthController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Pool Length',
                border: OutlineInputBorder(),
              ),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (val) => setState(() {
                _config = _config.copyWith(poolLength: int.tryParse(val) ?? 0);
              }),
            ),
            const SizedBox(height: 12),
            _buildUnitSegmentedControl(),
            const Divider(height: 32),
            const Text(
              '2. Set Target CSS Trial Distances',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _distanceLongController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Long Swim Trial Distance (${_config.unit.symbol})',
                helperText: 'Standard protocol default is 400m',
                border: const OutlineInputBorder(),
              ),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (val) => setState(() {
                _config = _config.copyWith(distanceLong: int.tryParse(val) ?? 0);
              }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _distanceShortController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Short Swim Trial Distance (${_config.unit.symbol})',
                helperText: 'Standard protocol default is 100m',
                border: const OutlineInputBorder(),
              ),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (val) => setState(() {
                _config = _config.copyWith(distanceShort: int.tryParse(val) ?? 0);
              }),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                onPressed: () => _saveAndProceed(userData),
                child: const Text('Next: Configure Roster Ranks', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitSegmentedControl() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: MeasurementUnit.values.map((unit) {
        return ChoiceChip(
          label: Text(unit.name.toUpperCase()),
          selected: _config.unit == unit,
          onSelected: (_) => setState(() {
            _config = _config.copyWith(unit: unit);
          }),
        );
      }).toList(),
    );
  }
}
