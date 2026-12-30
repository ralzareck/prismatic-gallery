import 'package:flutter/material.dart';

class ColorSwatch extends StatelessWidget {
  const ColorSwatch({super.key, required this.hex});

  final String? hex;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: parseColor(hex),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

Color parseColor(String? hex) {
  var value = hex ?? '#FF888888';
  if (value.startsWith('#')) value = value.substring(1);
  if (value.length == 6) value = 'FF$value';
  final intValue = int.tryParse(value, radix: 16);
  return intValue == null ? Colors.grey : Color(intValue);
}
