import 'package:flutter/material.dart';

class DistanceSwum extends StatelessWidget {
  final int distance;

  const DistanceSwum({
    super.key,
    required this.distance,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: Colors.blue, width: 2.0),
      ),
      child: Text('${distance}m'),
    );
  }
}
