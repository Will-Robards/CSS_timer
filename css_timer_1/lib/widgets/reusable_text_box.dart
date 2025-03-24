import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ReusableTextBox extends StatefulWidget {
  final String labelText;
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final ValueChanged<String>? onChanged; // Add onChanged callback
  final TextEditingController controller; // Add controller

  const ReusableTextBox({
    super.key, // Convert 'key' to a super parameter
    required this.labelText,
    this.keyboardType = TextInputType.text,
    this.inputFormatters = const [],
    this.onChanged, // Add onChanged parameter
    required this.controller, // Add required controller
  });

  @override
  State<ReusableTextBox> createState() => _ReusableTextBoxState();
}

class _ReusableTextBoxState extends State<ReusableTextBox> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_validateInput);
  }

  void _validateInput() {
    final text = widget.controller.text;
    if (text.isNotEmpty && (!RegExp(r'^\d+$').hasMatch(text) || int.parse(text) < 1 || int.parse(text) > 400)) {
      widget.controller.clear();
    }
    if (widget.onChanged != null) {
      widget.onChanged!(widget.controller.text); // Call onChanged callback with the current text
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_validateInput);
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      decoration: InputDecoration(
        border: OutlineInputBorder(),
        labelText: widget.labelText,
      ),
    );
  }
}
