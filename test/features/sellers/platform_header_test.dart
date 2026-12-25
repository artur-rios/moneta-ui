import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/l10n/app_localizations.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

Map<String, Object?> _empty() => {
  ...envelope(<Object?>[]),
  'pageNumber': 1,
  'pageSize': 100,
  'totalItems': 0,
  'totalPages': 0,
  'hasNextPage': false,
};

/// The button with [key], or the text button with [label] when it has no key.
Finder _button(String label, [Key? key]) =>
    key == null ? find.widgetWithText(TextButton, label) : find.byKey(key);

void main() {
  for (final locale in const [Locale('en', 'US'), Locale('pt', 'BR')]) {
    for (final width in const [360.0, 1440.0]) {
      testWidgets(
        'given the platform pages at $width in ${locale.languageCode}, when the header shows, then its section starts on the keyline, its links wrap under it from the keyline, and none passes the column',
        (tester) async {
          final api = FakeApi()
            ..on(
              'GET /api/platform/seller-invitations',
              FakeResponse(200, _empty()),
            );
          await pumpApp(
            tester,
            api,
            at: '/platform/seller-invitations',
            session: testSession(),
            locale: locale,
            size: Size(width, 900),
          );
          final l10n = lookupAppLocalizations(locale);
          final intro = find.text(l10n.sellerInvitationsIntro);
          final keyline = tester.getTopLeft(intro).dx;
          final column = tester
              .getRect(
                find.ancestor(of: intro, matching: find.byType(Column)).first,
              )
              .right;

          final section = tester.getRect(find.text(l10n.platformTitle));
          expect(section.left, keyline);
          final first = tester.getRect(
            _button(
              l10n.sellerInvitationsTitle,
              const Key('platform-invitations'),
            ),
          );
          // Under the section, the button's own edge on the keyline: its highlight ends where the column starts.
          expect(first.top, greaterThanOrEqualTo(section.bottom));
          expect(first.left, keyline);
          for (final button in [
            _button(
              l10n.sellerInvitationsTitle,
              const Key('platform-invitations'),
            ),
            _button(l10n.platformSellersTitle, const Key('platform-sellers')),
            _button(l10n.signOut),
          ]) {
            final rect = tester.getRect(button);
            expect(rect.left, greaterThanOrEqualTo(keyline));
            expect(rect.right, lessThanOrEqualTo(column));
          }
        },
      );
    }
  }
}
