import 'package:flutter/material.dart';
import 'package:numberpicker/numberpicker.dart';

class HBSelector extends StatefulWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const HBSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  State<HBSelector> createState() => _HBSelectorState();
}

class _HBSelectorState extends State<HBSelector> {
  late double _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value;
  }

  void _onValueChanged(double newValue) {
    setState(() {
      _currentValue = newValue;
    });
    widget.onChanged(newValue);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: [
        DecimalNumberPicker(
          value: _currentValue,
          minValue: 5,
          maxValue: 20,
          decimalPlaces: 1,
          onChanged: _onValueChanged,
        ),
      ],
    );
  }
}
