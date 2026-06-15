import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../../infrastructure/data_providers/user_data.dart';
import '../theme/app_colors.dart'; // INJECTED: Centralised design tokens system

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
      // UX OPTIMIZATION: Defaulting directly to 6 lanes to match standard pool configurations
      for (int i = 0; i < 6; i++) {
        _nameControllers.add(TextEditingController());
      }
    }
  }

  // Live Sync Engine: Commits entries on keystroke/modification, dropping empty inputs
  void _syncSquadToProvider() {
    final userData = Provider.of<UserData>(context, listen: false);
    
    // Core UX requirement: Filter out any empty rows silently without blocking warnings
    final List<String> cleanNames = _nameControllers
        .map((c) => c.text.trim())
        .where((name) => name.isNotEmpty)
        .toList();

    // Persist cleanly to underlying global infrastructure
    userData.saveData(cleanNames, cleanNames.length);
  }

  void _addSwimmerField() {
    if (_nameControllers.length >= 10) {
      _showFeedback('Maximum lane capacity of 10 swimmers reached.');
      return;
    }
    setState(() {
      _nameControllers.add(TextEditingController());
    });
    _syncSquadToProvider();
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
    _syncSquadToProvider();
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.structuralText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 60-30-10 Rule Theme Adaptation
    final ThemeData theme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.scaffoldBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.coreAccentBlue,
        primary: AppColors.coreAccentBlue,
        surface: AppColors.cardHousing,
      ),
    );

    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Swimmer Details', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: AppColors.cardHousing,
          elevation: 0,
        ),
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Input Swimmer Names',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.mutedLabel),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _nameControllers.length + 1, // +1 is the container slot for our ergonomic add button
                  itemBuilder: (context, index) {
                    // TAIL ROW POSITION: Renders the inline tactical creation switch
                    if (index == _nameControllers.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Center(
                          child: SizedBox(
                            height: 48, // 48dp sports touch target optimization
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.switchBackgroundUnselected,
                                side: const BorderSide(color: AppColors.borderUnselected),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                padding: const EdgeInsets.symmetric(horizontal: 24),
                              ),
                              onPressed: _addSwimmerField,
                              icon: const Icon(Icons.add_circle_outline, color: AppColors.coreAccentBlue),
                              label: const Text(
                                'ADD ATHLETE TO LANE',
                                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.coreAccentBlue),
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    // STANDARD FIELD ROWS: Bound to solid structural theme tokens
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.switchBackgroundUnselected,
                            child: Text(
                              '${index + 1}', 
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.structuralText),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 56, // M3 Standard Text Field Height
                              child: TextField(
                                controller: _nameControllers[index],
                                textCapitalization: TextCapitalization.words,
                                decoration: InputDecoration(
                                  labelText: 'Swimmer ${index + 1} Name',
                                  border: const OutlineInputBorder(),
                                  filled: true,
                                  fillColor: AppColors.cardHousing,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                                ),
                                onChanged: (_) => _syncSquadToProvider(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.criticalErrorAlert),
                            onPressed: () => _removeSwimmerField(index),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              
              // Bottom Help Deck reminding the coach that horizontal sliding handles layout navigation
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: Center(
                  child: Text(
                    '← Swipe to setup | Swipe to track clocks →',
                    style: TextStyle(color: AppColors.mutedLabel.withValues(alpha: 0.7), fontStyle: FontStyle.italic),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}