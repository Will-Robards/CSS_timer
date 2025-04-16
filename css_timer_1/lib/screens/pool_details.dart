import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/user_data.dart';
import '../widgets/reusable_text_box.dart';
import '../widgets/lanes_dropdown.dart';
import '../widgets/pool_length_button.dart'; // Import the new widget

class PoolDetails extends StatefulWidget {
  final String title;

  const PoolDetails({super.key, required this.title});

  @override
  State<PoolDetails> createState() => _PoolDetailsState();
}

class _PoolDetailsState extends State<PoolDetails> {
  late TextEditingController lengthController;

  @override
  void initState() {
    super.initState();
    final userData = Provider.of<UserData>(context, listen: false);
    lengthController = TextEditingController(text: userData.poolLength.toString());

    // Ensure default unit is "Meters"
    if (userData.selectedUnit == null) {
      userData.updateSelectedUnit('Meters');
    }
  }

  @override
  void dispose() {
    lengthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Enter Pool Length:'),
            ReusableTextBox(
              labelText: 'Enter Length',
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
                FilteringTextInputFormatter.allow(RegExp(r'^(?:400|[1-9]?[0-9]?[0-9]?)$')),
              ],
              controller: lengthController,
              onChanged: (value) {
                if (value.isNotEmpty) {
                  userData.updatePoolLength(int.parse(value));
                }
              },
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PoolLengthButton(
                  label: '25', // Change button text to 25
                  onPressed: () {
                    userData.updatePoolLength(25); // Set pool length to 25
                    lengthController.text = '25';
                  },
                ),
                const SizedBox(width: 10),
                PoolLengthButton(
                  label: '50', // Change button text to 50
                  onPressed: () {
                    userData.updatePoolLength(50); // Set pool length to 50
                    lengthController.text = '50';
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Select Unit:'),
            _buildUnitRadios(userData),
            const SizedBox(height: 20),
            const Divider(),
            const Text('Number of Lanes:'),
            LanesDropdown(
              initialValue: userData.selectedLanes,
              onChanged: (newValue) {
                userData.selectedLanes = newValue;
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                userData.clearSwimmerNames();
                lengthController.text = userData.poolLength.toString();
              },
              child: const Text('Clear All Data'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitRadios(UserData userData) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: <Widget>[
        Column(
          children: <Widget>[
            Radio<String>(
              value: 'Meters',
              groupValue: userData.selectedUnit,
              onChanged: (value) {
                userData.updateSelectedUnit(value!);
                lengthController.text = userData.poolLength.toString();
              },
            ),
            const Text('Meters'),
          ],
        ),
        Column(
          children: <Widget>[
            Radio<String>(
              value: 'Feet',
              groupValue: userData.selectedUnit,
              onChanged: (value) {
                userData.updateSelectedUnit(value!);
                lengthController.text = userData.poolLength.toString();
              },
            ),
            const Text('Feet'),
          ],
        ),
        Column(
          children: <Widget>[
            Radio<String>(
              value: 'Yards',
              groupValue: userData.selectedUnit,
              onChanged: (value) {
                userData.updateSelectedUnit(value!);
                lengthController.text = userData.poolLength.toString();
              },
            ),
            const Text('Yards'),
          ],
        ),
      ],
    );
  }
}
