import 'package:flutter/material.dart';

TextStyle getTextStyle({
  required double fontSize,
  required FontWeight fontWeight,
  required Color color,
  double? lineHeight,
  String? fontFamily,
}) {
  return TextStyle(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: lineHeight,
    fontFamily: fontFamily,
  );
}
