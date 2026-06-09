import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/user_data.dart'; // Retained temporarily for backward compatibility
import '../../domain/entities/pool_config.dart';

class PoolDetailsScreen extends StatefulWidget {
  final String title;

  const PoolDetailsScreen({super.key, required this.title});

  @override
  State<PoolDetailsScreen> createState() => _PoolDetailsScreenState();
}

class _PoolDetailsScreenState extends State<PoolDetailsScreen> {
  late TextEditingController _lengthController;
  late PoolConfig _currentConfig;

  @override
  void initState() {
    super.initState();
    final userData = Provider.of<UserData>(context, listen: false);
    
    // Initialise the interface tracking state from clean structural defaults
    _currentConfig = PoolConfig(
      length: userData.poolLength,
      unit: MeasurementUnit.fromString(userData.selectedUnit ?? 'meters'),
    );
    
    _lengthController = TextEditingController(text: _currentConfig.length.toString());
  }

  @override
  void dispose() {
    _lengthController.dispose();
    super.dispose();
  }

  void _updateLength(String value) {
    final parsed = int.tryParse(value) ?? 0;
    setState(() {
      _currentConfig = _currentConfig.copyWith(length: parsed);
    });
  }

  void _updateUnit(MeasurementUnit? unit) {
    if (unit == null) return;
    setState(() {
      _currentConfig = _currentConfig.copyWith(unit: unit);
    });
  }

  void _saveAndProceed(UserData userData) {
    if (!_currentConfig.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid pool length between 10m and 400m.')),
      );
      return;
    }

    // Persist cleanly via state layer
    userData.updatePoolLength(_currentConfig.length);
    userData.updateSelectedUnit(_currentConfig.unit.name);
    
    // Routinely transition forward through the configuration wizard flow
    Navigator.of(context).pushNamed('/user_details');
  }

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Configure Training Environment',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _lengthController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Pool Length',
                border: OutlineInputBorder(),
              ),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: _updateLength,
            ),
            const SizedBox(height: 20),
            _buildUnitSelector(),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => _saveAndProceed(userData),
                child: const Text('Next: Set Up Swimmers'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: MeasurementUnit.values.map((unit) {
        return ChoiceChip(
          label: Text(unit.name.toUpperCase()),
          selected: _currentConfig.unit == unit,
          onSelected: (_) => _updateUnit(unit),
        );
      }).toList(),
    );
  }
}
