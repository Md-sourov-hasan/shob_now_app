import 'package:flutter/widgets.dart';

class Sizer {
  static double _widthScale = 1;
  static double _heightScale = 1;

  static void init(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    _widthScale = size.width / 390;
    _heightScale = size.height / 844;
  }

  static double w(double value) => value * _widthScale;
  static double h(double value) => value * _heightScale;
  static double sp(double value) => value * _widthScale.clamp(.88, 1.15);
  static double r(double value) => value * _widthScale.clamp(.9, 1.16);
  static double get screenWidth => 390 * _widthScale;
  static double get screenHeight => 844 * _heightScale;

  static Widget verticalSpace(double value) => SizedBox(height: h(value));
  static Widget horizontalSpace(double value) => SizedBox(width: w(value));
}

extension SizerExt on num {
  double get w => Sizer.w(toDouble());
  double get h => Sizer.h(toDouble());
  double get sp => Sizer.sp(toDouble());
  double get r => Sizer.r(toDouble());
  Widget get verticalSpace => Sizer.verticalSpace(toDouble());
  Widget get horizontalSpace => Sizer.horizontalSpace(toDouble());
}
