import 'package:flutter/material.dart';

class SliderControl extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final String label;

  const SliderControl({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Slider(
          value: value,
          min: -1.0,
          max: 1.0,
          divisions: 20,
          label: value.toStringAsFixed(2),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
