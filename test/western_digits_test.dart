import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:jamiyati/main.dart';
import 'package:jamiyati/report_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'report amounts stay ASCII under an Arabic locale with native digits',
    () async {
      await initializeDateFormatting('ar_EG');
      Intl.withLocale('ar_EG', () {
        expect(ReportService.n(1234.5), '1,234.5');
        expect(ReportService.n(-12.75), '-12.75');
      });
    },
  );

  testWidgets(
    'Arabic calendar shows ASCII digits and accepts Arabic date input',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      await tester.pumpWidget(const JamiyatiApp());
      await tester.pump(const Duration(milliseconds: 400));
      final context = tester.element(find.byType(Navigator).first);
      final localizations = MaterialLocalizations.of(context);
      final date = DateTime(2026, 12, 8);
      expect(localizations.formatMonthYear(date), contains('2026'));
      expect(localizations.formatDecimal(28), '28');
      expect(localizations.parseCompactDate('٨/١٢/٢٠٢٦'), date);
      expect(localizations.parseCompactDate('۸/۱۲/۲۰۲۶'), date);
      expect(localizations.parseCompactDate('8/12/2026'), date);
      expect(localizations.parseCompactDate('31/2/2026'), isNull);
      expect(Directionality.of(context), TextDirection.rtl);
    },
  );
}
