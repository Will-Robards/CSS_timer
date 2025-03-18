import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ReusableTextBoxInteger extends StatefulWidget {
  final String labelText;
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;

  const ReusableTextBoxInteger({
    super.key, // Convert 'key' to a super parameter
    required this.labelText,
    this.keyboardType = TextInputType.text,
    this.inputFormatters = const [],
  });

  @override
  State<ReusableTextBoxInteger> createState() => _ReusableTextBoxIntegerState();
}

class _ReusableTextBoxIntegerState extends State<ReusableTextBoxInteger> {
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
  }

  @override
  void dispose() {
    _controller.removeListener(_validateInput);
    _controller.dispose(); // Clean up the controller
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
