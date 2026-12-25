import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/theme.dart';
import 'package:moneta_ui/shared/billing_states.dart';
import 'package:moneta_ui/shared/widgets/state_heading.dart';

Future<void> _pump(WidgetTester tester, double width) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: MonetaTheme.light(),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: const StateHeading(
              text: 'Storage add-on',
              state: 'Payment overdue',
              tone: BifrostTone.warning,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'given room, when drawn, then the state is a pill in its tone beside the text',
    (tester) async {
      await _pump(tester, 600);

      final pill = tester.widget<BifrostStatusPill>(
        find.byType(BifrostStatusPill),
      );
      expect(pill.label, 'Payment overdue');
      expect(pill.tone, BifrostTone.warning);
      expect(find.text('Payment overdue'), findsOneWidget);
      expect(
        tester.getCenter(find.byType(BifrostStatusPill)).dy,
        closeTo(tester.getCenter(find.text('Storage add-on')).dy, 1),
      );
    },
  );

  testWidgets(
    'given a narrow line, when drawn, then the pill wraps under the text and nothing overflows',
    (tester) async {
      await _pump(tester, 200);

      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.byType(BifrostStatusPill)).dy,
        greaterThan(tester.getBottomLeft(find.text('Storage add-on')).dy),
      );
    },
  );

  test('given each state, when toned, then in force reads as success, waiting as info, behind as warning, stopped as error, ended as neutral', () {
    expect(subscriptionStateTone('Active'), BifrostTone.success);
    expect(subscriptionStateTone('Trialing'), BifrostTone.info);
    expect(subscriptionStateTone('PastDue'), BifrostTone.warning);
    expect(subscriptionStateTone('Suspended'), BifrostTone.error);
    expect(subscriptionStateTone('Canceled'), BifrostTone.neutral);
    expect(billStateTone('Paid'), BifrostTone.success);
    expect(billStateTone('Open'), BifrostTone.info);
    expect(billStateTone('Void'), BifrostTone.neutral);
  });
}
