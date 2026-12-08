import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;

import 'association_input.dart';

/// Keep Arabic layout/month names but use 0–9 in system Material pickers.
const westernArabicMaterialDelegate = _WesternArabicMaterialDelegate();

class _WesternArabicMaterialDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _WesternArabicMaterialDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ar';

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    await initializeDateFormatting('ar');
    DateFormat western(DateFormat formatter) =>
        formatter..useNativeDigits = false;
    return _WesternArabicMaterial(
      fullYearFormat: western(DateFormat.y('ar')),
      compactDateFormat: western(DateFormat('d/M/yyyy', 'ar')),
      shortDateFormat: western(DateFormat.yMMMd('ar')),
      mediumDateFormat: western(DateFormat.MMMEd('ar')),
      longDateFormat: western(DateFormat.yMMMMEEEEd('ar')),
      yearMonthFormat: western(DateFormat.yMMMM('ar')),
      shortMonthDayFormat: western(DateFormat.MMMd('ar')),
      decimalFormat: NumberFormat.decimalPattern('en'),
      twoDigitZeroPaddedFormat: NumberFormat('00', 'en'),
    );
  }

  @override
  bool shouldReload(_WesternArabicMaterialDelegate old) => false;
}

class _WesternArabicMaterial extends MaterialLocalizationAr {
  const _WesternArabicMaterial({
    required super.fullYearFormat,
    required super.compactDateFormat,
    required super.shortDateFormat,
    required super.mediumDateFormat,
    required super.longDateFormat,
    required super.yearMonthFormat,
    required super.shortMonthDayFormat,
    required super.decimalFormat,
    required super.twoDigitZeroPaddedFormat,
  });

  @override
  DateTime? parseCompactDate(String? inputString) => super.parseCompactDate(
    inputString == null
        ? null
        : westernDigits(
            inputString,
          ).replaceAll(RegExp(r'[\u200e\u200f\u061c]'), '').trim(),
  );
}
