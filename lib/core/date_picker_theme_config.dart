import 'package:flutter/material.dart' hide DatePickerTheme;
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';

class DatePickerThemeConfig {
  DatePickerThemeConfig._();

  static DatePickerTheme of(BuildContext context) {
    return DatePickerTheme(
      cancelStyle: const TextStyle(color: Colors.white),
      doneStyle: TextStyle(
        color: Theme.of(context).colorScheme.secondary,
      ),
      itemStyle: const TextStyle(color: Colors.white),
      containerHeight: 210.0,
      titleHeight: 60.0,
      headerColor: Theme.of(context).primaryColor,
      backgroundColor: Colors.grey.shade900,
    );
  }
}
