import 'package:flutter/material.dart';

class SwimmerName extends StatelessWidget {
  final String name;

  const SwimmerName({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Text(name),
    );
  }
}
