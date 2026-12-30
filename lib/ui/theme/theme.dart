import 'package:flutter/material.dart';

import 'color.dart';
import 'type.dart';

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colorScheme = dark
      ? const ColorScheme.dark(
          primary: purple80,
          secondary: purpleGrey80,
          tertiary: pink80,
        )
      : const ColorScheme.light(
          primary: purple40,
          secondary: purpleGrey40,
          tertiary: pink40,
        );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    textTheme: buildTypography(),
  );
}
