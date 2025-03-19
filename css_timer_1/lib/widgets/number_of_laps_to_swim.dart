import 'package:flutter/material.dart';

class NumberOfLapsToSwim extends StatefulWidget {
  final int initialValue;
  final ValueChanged<int> onChanged;

  const NumberOfLapsToSwim({
    super.key,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  NumberOfLapsToSwimState createState() => NumberOfLapsToSwimState(); // Make class public
}

class NumberOfLapsToSwimState extends State<NumberOfLapsToSwim> { // Make class public
  int _selectedNumber = 2;

  @override
  void initState() {
    super.initState();
    _selectedNumber = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButton<int>(
      value: _selectedNumber,
      items: List.generate(20, (index) => 2 + index * 2)
          .map((number) => DropdownMenuItem<int>(
                value: number,
                child: Text(number.toString()),
              ))
          .toList(),
      onChanged: (value) {
        setState(() {
          _selectedNumber = value!;
        });
        widget.onChanged(_selectedNumber);
      },
    );
  }
}
