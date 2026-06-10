import 'package:flutter/material.dart';
import '../../domain/entities/pool_config.dart'; // To fetch our clean MeasurementUnit symbols

class DistanceSwumDisplay extends StatelessWidget {
  final int distance;
  final MeasurementUnit unit;

  const DistanceSwumDisplay({
    super.key,
    required this.distance,
    this.unit = MeasurementUnit.meters,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: Colors.blue, 
          width: 2.0,
        ),
      ),
      child: Text(
        '$distance${unit.symbol}',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.blueGrey,
        ),
      ),
    );
  }
}
