import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/theme.dart';
import 'package:moneta_ui/shared/widgets/notice.dart';

Future<void> _pump(
  WidgetTester tester,
  ThemeData theme,
  Widget notice, {
  bool settle = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(BifrostSpace.s16),
          child: notice,
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  }
}

void main() {
  for (final (name, theme) in [
    ('light', MonetaTheme.light()),
    ('dark', MonetaTheme.dark()),
  ]) {
    for (final tone in BifrostTone.values) {
      testWidgets(
        'given a ${tone.name} notice in the $name theme, when drawn, then its icon is the tone\'s and its text is readable on its fill',
        (tester) async {
          await _pump(
            tester,
            theme,
            Notice(message: 'Your card was declined.', tone: tone),
          );

          final icon = tester.widget<Icon>(find.byType(Icon));
          expect(icon.icon, tone.icon);
          expect(icon.color, tone.colorIn(theme.extension<BifrostColors>()!));
          expect(find.text('Your card was declined.'), findsOneWidget);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        },
      );
    }
  }

  testWidgets(
    'given an error notice, when drawn, then it is announced as it appears, with its message alone',
    (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        MonetaTheme.light(),
        const Notice(message: 'Card payment is unavailable.'),
      );

      final node = tester.getSemantics(
        find.ancestor(
          of: find.text('Card payment is unavailable.'),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && widget.properties.liveRegion == true,
          ),
        ),
      );
      expect(node.flagsCollection.isLiveRegion, isTrue);
      expect(node.label, 'Card payment is unavailable.');
      handle.dispose();
    },
  );

  testWidgets(
    'given a notice of something under way, when drawn, then a progress indicator takes the icon\'s place',
    (tester) async {
      await _pump(
        tester,
        MonetaTheme.light(),
        const Notice(
          message: 'Confirming your payment…',
          tone: BifrostTone.neutral,
          busy: true,
        ),
        // The indicator turns for as long as it is shown.
        settle: false,
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(Icon), findsNothing);
    },
  );

  testWidgets(
    'given a key, when the notice is drawn, then the key finds the banner',
    (tester) async {
      await _pump(
        tester,
        MonetaTheme.light(),
        const Notice(message: 'Declined.', key: Key('checkout-notice')),
      );

      expect(
        find.descendant(
          of: find.byKey(const Key('checkout-notice')),
          matching: find.text('Declined.'),
        ),
        findsOneWidget,
      );
    },
  );
}
