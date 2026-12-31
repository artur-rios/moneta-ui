import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/l10n/app_localizations.dart';
import 'package:moneta_ui/shared/session/session.dart';
import 'package:moneta_ui/shared/widgets/notice.dart';

import '../../support/fake_api.dart';
import '../../support/pump_app.dart';

const _seller = 's-1';
final _readOnly = lookupAppLocalizations(const Locale('en'))
    .sellerSuspendedReadOnly;

/// UC-03 AF-06: a suspended seller is read-only to every member, and each of its pages says why the same way.
void main() {
  for (final page in const [
    'settings',
    'catalogue',
    'coupons',
    'integrations',
    'payment-accounts',
    'payment-orders',
    'manual-pix',
    'manual-pix-payments',
    'members',
  ]) {
    testWidgets(
      'given a suspended seller, when its $page page opens, then it says the seller is read-only in a notice',
      (tester) async {
        final api = FakeApi()
          ..on(
            'GET /api/me/sellers',
            FakeResponse(
              200,
              envelope({
                'sellers': [
                  membership(
                    _seller,
                    'Alpha',
                    role: 'Owner',
                    state: 'Suspended',
                  ),
                ],
              }),
            ),
          );
        await pumpApp(
          tester,
          api,
          at: '/sellers/$_seller/$page',
          session: testSession(role: SessionRole.member),
        );

        expect(find.text(_readOnly), findsOneWidget);
        expect(find.widgetWithText(Notice, _readOnly), findsOneWidget);
      },
    );
  }
}
