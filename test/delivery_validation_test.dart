import 'package:flutter_test/flutter_test.dart';
import 'package:jamiyati/controller.dart';
import 'package:jamiyati/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'rejects non-finite amounts without mutating or persisting the ledger',
    () async {
      SharedPreferences.setMockInitialValues({});
      final controller = JamiyatiController();
      addTearDown(controller.dispose);
      final a = Association(
        id: 'a',
        name: 'مجموعة تجريبية',
        amount: 40,
        startYear: 2026,
        startMonth: 12,
        monthsCount: 2,
        members: [
          Member(id: 'm1', name: 'سالم', phone: '', turn: 1),
          Member(id: 'm2', name: 'ندى', phone: '', turn: 2),
        ],
      );
      controller.associations.add(a);

      for (final invalid in [
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        expect(
          await controller.addDelivery(a, 0, invalid, DateTime(2026, 12, 8)),
          isFalse,
        );
      }
      expect(a.deliveryFor(0), isEmpty);
      expect(a.activity, isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('associations'), isNull);
    },
  );
}
