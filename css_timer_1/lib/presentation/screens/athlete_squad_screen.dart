import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../infrastructure/data_providers/user_data.dart';
import '../theme/app_colors.dart';

class AthleteSquadScreen extends StatefulWidget {
  const AthleteSquadScreen({super.key});

  @override
  State<AthleteSquadScreen> createState() => _AthleteSquadScreenState();
}

class _AthleteSquadScreenState extends State<AthleteSquadScreen> {
  final Map<int, TextEditingController> _controllers = {};
  final Map<int, FocusNode> _focusNodes = {};

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  TextEditingController _getControllerForIndex(int index, String currentText) {
    if (!_controllers.containsKey(index)) {
      _controllers[index] = TextEditingController(text: currentText);
      _focusNodes[index] = FocusNode();
    } else {
      final node = _focusNodes[index];
      if (_controllers[index]!.text != currentText && node != null && !node.hasFocus) {
        _controllers[index]!.text = currentText;
      }
    }
    return _controllers[index]!;
  }

  void _syncSquadToProvider(int totalItemsCount) {
    final userData = Provider.of<UserData>(context, listen: false);
    
    // Generate the complete list of entries, keeping empty values intact as placeholders
    final List<String> currentNames = List.generate(totalItemsCount, (i) {
      return _controllers[i]?.text.trim() ?? '';
    });

    userData.saveData(currentNames, currentNames.length);
  }

  void _addSwimmerField(UserData userData) {
    if (userData.swimmerNames.length >= 10) {
      _showFeedback('Maximum lane capacity of 10 swimmers reached.');
      return;
    }
    
    final updatedNames = List<String>.from(userData.swimmerNames)..add('');
    userData.saveData(updatedNames, updatedNames.length);
  }

  void _removeSwimmerField(int index, UserData userData) {
    if (userData.swimmerNames.length <= 1) {
      _showFeedback('A swim timing trial requires at least one active athlete.');
      return;
    }

    if (_controllers.containsKey(index)) {
      _controllers[index]!.dispose();
      _controllers.remove(index);
    }
    if (_focusNodes.containsKey(index)) {
      _focusNodes[index]!.dispose();
      _focusNodes.remove(index);
    }

    final updatedNames = List<String>.from(userData.swimmerNames)..removeAt(index);
    
    final Map<int, TextEditingController> shiftedControllers = {};
    final Map<int, FocusNode> shiftedFocusNodes = {};
    
    for (int i = 0; i < updatedNames.length; i++) {
      if (i >= index) {
        if (_controllers.containsKey(i + 1)) shiftedControllers[i] = _controllers[i + 1]!;
        if (_focusNodes.containsKey(i + 1)) shiftedFocusNodes[i] = _focusNodes[i + 1]!;
      } else {
        if (_controllers.containsKey(i)) shiftedControllers[i] = _controllers[i]!;
        if (_focusNodes.containsKey(i)) shiftedFocusNodes[i] = _focusNodes[i]!;
      }
    }
    
    _controllers.clear();
    _controllers.addAll(shiftedControllers);
    _focusNodes.clear();
    _focusNodes.addAll(shiftedFocusNodes);

    userData.saveData(updatedNames, updatedNames.length);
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
    final userData = Provider.of<UserData>(context, listen: true);
    
    // ✅ RESTORED DEFAULT BEHAVIOR: If empty, auto-populate with 6 default empty lanes
    if (userData.swimmerNames.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        userData.saveData(List.generate(6, (i) => ''), 6);
      });
    }

    final currentNames = userData.swimmerNames;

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
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: currentNames.length + 1, 
                  itemBuilder: (context, index) {
                    
                    if (index == currentNames.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 4.0, bottom: 16.0),
                        child: Center(
                          child: IconButton(
                            onPressed: () => _addSwimmerField(userData),
                            icon: const Icon(
                              Icons.add_circle_outline, 
                              color: AppColors.coreAccentBlue,
                              size: 36.0,
                            ),
                            tooltip: 'Add Athlete to Lane',
                          ),
                        ),
                      );
                    }

                    final String swimmerName = currentNames[index];
                    final controller = _getControllerForIndex(index, swimmerName);
                    final focusNode = _focusNodes[index];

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
                              height: 56, 
                              child: TextField(
                                controller: controller,
                                focusNode: focusNode,
                                textCapitalization: TextCapitalization.words,
                                decoration: InputDecoration(
                                  labelText: swimmerName.isEmpty ? 'Lane ${index + 1} Swimmer' : 'Swimmer ${index + 1} Name',
                                  border: const OutlineInputBorder(),
                                  filled: true,
                                  fillColor: AppColors.cardHousing,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                                ),
                                onChanged: (_) => _syncSquadToProvider(currentNames.length),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.criticalErrorAlert),
                            onPressed: () => _removeSwimmerField(index, userData),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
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