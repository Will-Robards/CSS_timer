import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/user_data.dart';
import '../widgets/reusable_text_box.dart';
import '../widgets/lanes_dropdown.dart';

class PoolDetails extends StatelessWidget {
  final String title;

  const PoolDetails({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Select Pool Length:'),
            _buildLengthRadio(25, userData),
            _buildLengthRadio(50, userData),
            _buildOtherLengthInput(userData),
            const SizedBox(height: 20),
            if (userData.selectedLength == 0) const Text('Select Unit:'),
            if (userData.selectedLength == 0) _buildUnitRadios(userData),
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
              },
              child: const Text('Clear All Data'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLengthRadio(int value, UserData userData) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Radio<int>(
              value: value,
              groupValue: userData.selectedLength,
              onChanged: (value) {
                userData.updateSelectedLength(value!);
                if (value == 25 || value == 50) {
                  userData.updateSelectedUnit(null);
                }
              },
            ),
            Text('${value}m'),
          ],
        ),
      ],
    );
  }

  Widget _buildOtherLengthInput(UserData userData) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Radio<int>(
              value: 0,
              groupValue: userData.selectedLength,
              onChanged: (value) {
                userData.updateSelectedLength(value!);
                if (userData.selectedUnit == null) {
                  userData.updateSelectedUnit('Meters');
                }
              },
            ),
            const Text('Other'),
          ],
        ),
        if (userData.selectedLength == 0)
          ReusableTextBox(
            labelText: 'Enter Length',
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
              FilteringTextInputFormatter.allow(RegExp(r'^(?:400|[1-9]?[0-9]?[0-9]?)$')),
            ],
            onChanged: (value) {
              userData.savePoolLength(int.parse(value)); // Correct the method call
            },
          ),
      ],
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
              },
            ),
            const Text('Yards'),
          ],
        ),
      ],
    );
  }
}
