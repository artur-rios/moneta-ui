import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/theme.dart';
import 'package:moneta_ui/shared/widgets/flush.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
}) => tester.pumpWidget(
  MaterialApp(
    theme: MonetaTheme.light(),
    home: Directionality(
      textDirection: direction,
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(key: Key('column'), height: 1),
              child,
            ],
          ),
        ),
      ),
    ),
  ),
);

void main() {
  for (final direction in TextDirection.values) {
    testWidgets(
      'given a link flush at its start in ${direction.name}, when drawn, then its label starts on the column\'s start edge',
      (tester) async {
        var taps = 0;
        await _pump(
          tester,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Flush(
              start: true,
              child: TextButton(
                onPressed: () => taps++,
                child: const Text('Sellers'),
              ),
            ),
          ),
          direction: direction,
        );
        final column = tester.getRect(find.byKey(const Key('column')));
        final label = tester.getRect(find.text('Sellers'));

        expect(
          direction == TextDirection.ltr ? label.left : label.right,
          direction == TextDirection.ltr ? column.left : column.right,
        );
        await tester.tap(find.text('Sellers'));
        expect(taps, 1);
      },
    );
  }

  testWidgets(
    'given a link flush at its end beside a heading, when drawn, then its label ends on the column\'s end edge',
    (tester) async {
      await _pump(
        tester,
        Row(
          children: [
            const Expanded(child: Text('Your details')),
            Flush(
              end: true,
              child: TextButton(onPressed: () {}, child: const Text('Change')),
            ),
          ],
        ),
      );

      expect(
        tester.getRect(find.text('Change')).right,
        tester.getRect(find.byKey(const Key('column'))).right,
      );
    },
  );
}
