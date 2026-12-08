import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jamiyati/app_theme.dart';
import 'package:jamiyati/controller.dart';
import 'package:jamiyati/details_page.dart';
import 'package:jamiyati/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'partial delivery shows an inline error and saves Arabic input exactly',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final controller = JamiyatiController();
      addTearDown(controller.dispose);
      final now = DateTime.now();
      final a = Association(
        id: 'a',
        name: 'جمعية الاختبار',
        amount: 75,
        startYear: now.year,
        startMonth: now.month,
        monthsCount: 2,
        members: [
          Member(id: 'm1', name: 'سالم', phone: '', turn: 1),
          Member(id: 'm2', name: 'ندى', phone: '', turn: 2),
        ],
      );
      controller.associations.add(a);
      await tester.binding.setSurfaceSize(const Size(430, 840));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          builder: (context, child) =>
              Directionality(textDirection: TextDirection.rtl, child: child!),
          home: DetailsPage(controller: controller, association: a),
        ),
      );
      final partial = find.text('تسليم جزئي');
      await tester.scrollUntilVisible(
        partial,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(partial);
      await tester.pumpAndSettle();
      final amount = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(amount, '٢٠٠');
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();
      expect(find.text('لا يمكن تجاوز المبلغ المتبقي.'), findsOneWidget);
      expect(a.deliveryFor(0), isEmpty);
      await tester.enterText(amount, '٢٥٫٥٠');
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();
      expect(a.deliveryFor(0).single.amount, 25.50);
      expect(a.deliveryRemaining(0), 124.50);
      expect(tester.takeException(), isNull);
    },
  );
}
