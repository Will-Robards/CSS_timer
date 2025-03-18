import 'package:flutter/material.dart';

class ReusableTextBoxText extends StatelessWidget {
  final String labelText;
  final TextInputType keyboardType;
  final TextEditingController controller; // Add controller
  final ValueChanged<String>? onChanged; // Add onChanged callback

  const ReusableTextBoxText({
    super.key, // Convert to super parameter
    required this.labelText,
    this.keyboardType = TextInputType.text,
    required this.controller, // Add required controller
    this.onChanged, // Add onChanged parameter
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller, // Use controller
      decoration: InputDecoration(
        labelText: labelText,
        border: OutlineInputBorder(),
      ),
      keyboardType: keyboardType,
      onChanged: onChanged, // Call onChanged callback
    );
  }
}
