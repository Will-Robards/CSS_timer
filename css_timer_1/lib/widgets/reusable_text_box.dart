import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ReusableTextBox extends StatefulWidget {
  final String labelText;
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final ValueChanged<String>? onChanged; // Add onChanged callback

  const ReusableTextBox({
    super.key, // Convert 'key' to a super parameter
    required this.labelText,
    this.keyboardType = TextInputType.text,
    this.inputFormatters = const [],
    this.onChanged, // Add onChanged parameter
  });

  @override
  State<ReusableTextBox> createState() => _ReusableTextBoxState();
}

class _ReusableTextBoxState extends State<ReusableTextBox> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_validateInput);
  }

  void _validateInput() {
    final text = _controller.text;
    if (text.isNotEmpty && (!RegExp(r'^\d+$').hasMatch(text) || int.parse(text) < 1 || int.parse(text) > 400)) {
      _controller.clear();
    }
    if (widget.onChanged != null) {
      widget.onChanged!(_controller.text); // Call onChanged callback with the current text
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_validateInput);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      decoration: InputDecoration(
        border: OutlineInputBorder(),
        labelText: widget.labelText,
      ),
    );
  }
}
