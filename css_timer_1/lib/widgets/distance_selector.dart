import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_data.dart';

class DistanceSelector extends StatelessWidget {
  final int distanceToSwim; // Change variable name
  final ValueChanged<int> onDistanceSelected;

  const DistanceSelector({
    super.key,
    required this.distanceToSwim, // Change variable name
    required this.onDistanceSelected,
  });

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context, listen: false);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Use distanceToSwim value and selectedUnit
        Text('Distance to Swim: $distanceToSwim ${getUnit(userData.selectedUnit)}'), // Change variable name
      ],
    );
  }

  static String getUnit(String? unit) {
    return unit ?? 'm';
  }
}
