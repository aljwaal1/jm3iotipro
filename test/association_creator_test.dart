import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jamiyati/app_theme.dart';
import 'package:jamiyati/association_creator.dart';
import 'package:jamiyati/controller.dart';
import 'package:jamiyati/models.dart';

Finder field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> start(
  WidgetTester tester,
  ValueChanged<Association?> saved,
) async {
  final controller = JamiyatiController();
  addTearDown(controller.dispose);
  await tester.binding.setSurfaceSize(const Size(320, 720));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.35)),
          child: child!,
        ),
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => saved(
              await Navigator.of(context).push<Association>(
                MaterialPageRoute(
                  builder: (_) => CreateAssociationPage(controller: controller),
                ),
              ),
            ),
            child: const Text('ابدأ'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('ابدأ'));
  await tester.pumpAndSettle();
}

Future<void> type(WidgetTester tester, String label, String value) async {
  final input = field(label);
  await tester.ensureVisible(input);
  await tester.enterText(input, value);
  await tester.pumpAndSettle();
}

Future<void> addMember(WidgetTester tester, String name) async {
  final add = find.text('إضافة يدويًا');
  if (add.evaluate().isEmpty) await tester.scrollUntilVisible(add, 125);
  await tester.ensureVisible(add);
  await tester.tap(add);
  await tester.pumpAndSettle();
  await type(tester, 'الاسم', name);
  await tester.tap(find.text('إضافة'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('creates from Arabic-keyboard amount, year and due day', (
    tester,
  ) async {
    Association? association;
    await start(tester, (value) => association = value);
    await type(tester, 'اسم الجمعية', 'صندوق الرفاق');
    await type(tester, 'قيمة القسط لكل عضو', '١٬٢٣٤٫٥٠');
    await type(tester, 'سنة البداية', '٢٠٢٧');
    await type(tester, 'يوم استحقاق القسط', '١٨');
    await addMember(tester, 'سالم');
    await addMember(tester, 'ندى');
    await tester.tap(find.text('إنشاء الجمعية'));
    await tester.pumpAndSettle();
    expect(association?.amount, 1234.50);
    expect(association?.startYear, 2027);
    expect(association?.dueDay, 18);
    expect(association?.members.map((member) => member.name), ['سالم', 'ندى']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not silently clamp a mistyped due day', (tester) async {
    Association? association;
    await start(tester, (value) => association = value);
    await type(tester, 'اسم الجمعية', 'صندوق الرفاق');
    await type(tester, 'قيمة القسط لكل عضو', '50.00');
    await type(tester, 'يوم استحقاق القسط', '31');
    await addMember(tester, 'سالم');
    await addMember(tester, 'ندى');
    await tester.tap(find.text('إنشاء الجمعية'));
    await tester.pumpAndSettle();
    expect(association, isNull);
    expect(find.byType(CreateAssociationPage), findsOneWidget);
  });
}
