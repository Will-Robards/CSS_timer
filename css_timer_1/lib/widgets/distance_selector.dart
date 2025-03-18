import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_data.dart';

class DistanceSelector extends StatelessWidget {
  final int selectedDistance;
  final ValueChanged<int> onDistanceSelected;

  const DistanceSelector({
    super.key,
    required this.selectedDistance,
    required this.onDistanceSelected,
  });

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserData>(context, listen: false);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildDistanceButton(context, 200, userData),
        const SizedBox(width: 10),
        _buildDistanceButton(context, 400, userData),
      ],
    );
  }

  Widget _buildDistanceButton(BuildContext context, int distance, UserData userData) {
    return ElevatedButton(
      onPressed: () {
        onDistanceSelected(distance);
        userData.updateSelectedDistance(distance);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: selectedDistance == distance ? Colors.blue : Colors.grey,
      ),
      child: Text('${distance}m'),
    );
  }
}
