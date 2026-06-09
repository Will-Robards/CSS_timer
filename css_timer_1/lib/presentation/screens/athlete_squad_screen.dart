import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_data.dart'; // Retained transiently for infrastructure state mapping
import '../../domain/entities/athlete_squad.dart';
import '../../domain/entities/swim_trial_type.dart';

class AthleteSquadScreen extends StatefulWidget {
  const AthleteSquadScreen({super.key});

  @override
  State<AthleteSquadScreen> createState() => _AthleteSquadScreenState();
}

class _AthleteSquadScreenState extends State<AthleteSquadScreen> {
  final List<TextEditingController> _nameControllers = [];

  @override
  void initState() {
    super.initState();
    _loadExistingSquad();
  }

  @override
  void dispose() {
    for (final controller in _nameControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _loadExistingSquad() {
    final userData = Provider.of<UserData>(context, listen: false);
    final existingNames = userData.swimmerNames;

    if (existingNames.isNotEmpty) {
      for (final name in existingNames) {
        _nameControllers.add(TextEditingController(text: name));
      }
    } else {
      // Default to 4 empty lanes to welcome the coach with a clean layout interface
      for (int i = 0; i < 4; i++) {
        _nameControllers.add(TextEditingController());
      }
    }
  }

  void _addSwimmerField() {
    if (_nameControllers.length >= 10) {
      _showFeedback('Maximum lane capacity of 10 swimmers reached.');
      return;
    }
    setState(() {
      _nameControllers.add(TextEditingController());
    });
  }

  void _removeSwimmerField(int index) {
    if (_nameControllers.length <= 1) {
      _showFeedback('A swim timing trial requires at least one active athlete.');
      return;
    }
    setState(() {
      final removed = _nameControllers.removeAt(index);
      removed.dispose();
    });
  }

  void _proceedToTiming(UserData userData) {
    final rawNames = _nameControllers.map((c) => c.text).toList();
    final squad = AthleteSquad(swimmerNames: rawNames);

    if (!squad.isValid) {
      _showFeedback('Invalid Squad Configuration! Ensure all fields are filled and there are no empty entries.');
      return;
    }

    final validatedNames = squad.cleanNames;

    // Mass-commit the finalized names into the infrastructure layer safely 
    // This replaces volatile parallel array mutations mid-keystroke
    userData.saveData(validatedNames, validatedNames.length);

    // Prompt the coach to select the trial execution mode
    _showTrialTypeSelectionDialog();
  }

  void _showTrialTypeSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Execution Protocol'),
          content: const Text('Which distance trial are you deploying to the lane right now?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pushNamed('/unified_timer', arguments: SwimTrialType.short);
              },
              child: Text(SwimTrialType.short.displayName.toUpperCase()),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pushNamed('/unified_timer', arguments: SwimTrialType.long);
              },
              child: Text(SwimTrialType.long.displayName.toUpperCase()),
            ),
          ],
        );
      },
    );
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Athlete Squad Management'),
        actions: [
          IconButton(
            icon: const SizeBoxedIcon(Icons.person_add),
            tooltip: 'Add Athlete to Lane',
            onPressed: _addSwimmerField,
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Assign Swimmers to Active Lane Order',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _nameControllers.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _nameControllers[index],
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              labelText: 'Swimmer ${index + 1} Name',
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () => _removeSwimmerField(index),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  onPressed: () => _proceedToTiming(userData),
                  child: const Text(
                    'Proceed to Race Timing', 
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SizeBoxedIcon extends StatelessWidget {
  final IconData icon;
  const SizeBoxedIcon(this.icon, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Icon(icon),
    );
  }
}
