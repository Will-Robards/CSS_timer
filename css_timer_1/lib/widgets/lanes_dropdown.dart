import 'package:flutter/material.dart';

class LanesDropdown extends StatefulWidget {
  final int initialValue;
  final ValueChanged<int> onChanged;

  const LanesDropdown({
    super.key,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<LanesDropdown> createState() => _LanesDropdownState();
}

class _LanesDropdownState extends State<LanesDropdown> {
  late int _selectedLanes;

  @override
  void initState() {
    super.initState();
    _selectedLanes = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButton<int>(
      value: _selectedLanes,
      onChanged: (int? newValue) {
        setState(() {
          _selectedLanes = newValue!;
        });
        widget.onChanged(_selectedLanes);
      },
      items: List<DropdownMenuItem<int>>.generate(
        10,
        (int index) => DropdownMenuItem<int>(
          value: index + 1,
          child: Text('${index + 1}'),
        ),
      ),
    );
  }
}
