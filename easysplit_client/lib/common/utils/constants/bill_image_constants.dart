import 'package:easysplit_flutter/common/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Sizes, colors and the empty receipt used by the shareable bill image.
class BillImageConstants {
  static const double baseWidth = 393;
  static const double baseHeight = 282;
  static const double itemLineHeight = 22;
  static const double itemTextWidth = 230;
  static const double itemAmountWidth = 130;
  static const String shareByAllText = 'Shared by all';
  static const Color unassignedItemColor = Color.fromRGBO(255, 72, 70, 1);
  static const Color additionalChargesColor = AppColors.labelSecondary;

  static const Map<String, dynamic> emptyReceiptData = {
    "additional_charges": [
      {"amount": 0, "key": 1, "name": "Service Charge"},
      {"amount": 0, "key": 2, "name": "GST"}
    ],
    "additional_discounts": [
      {"amount": 0, "key": 1, "name": "Discount"}
    ],
    "items": [],
    "total": 0,
    "location": null,
  };

  static const TextStyle textStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: BillImageConstants.itemLineHeight / 16,
    fontFamily: 'Poppins',
  );
}
