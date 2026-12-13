import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/shared/preferences.dart';
import 'package:moneta_ui/shared/session/sellers.dart';

import '../../support/fake_api.dart';

void main() {
  late FakeApi api;
  late MemoryPreferences preferences;

  ProviderContainer open({bool signedIn = true}) {
    final container = ProviderContainer(
      overrides: [
        ...fakeApiOverrides(
          api,
          session: signedIn ? testSession() : null,
          preferences: preferences,
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    api = FakeApi();
    preferences = MemoryPreferences();
  });

  test('given a signed-in person, when their sellers are read, then each comes with their role', () async {
    api.on(
      'GET /api/me/sellers',
      FakeResponse(
        200,
        envelope({
          'sellers': [
            membership('s-1', 'Alpha', role: 'Owner'),
            membership('s-2', 'Zeta', role: 'Viewer', state: 'Suspended'),
          ],
        }),
      ),
    );

    final sellers = await open().read(mySellersProvider.future);

    expect(sellers.map((seller) => seller.name), ['Alpha', 'Zeta']);
    expect(sellers.first.role, SellerRole.owner);
    expect(sellers.first.active, isTrue);
    expect(sellers.last.role, SellerRole.viewer);
    expect(sellers.last.active, isFalse);
  });

  test('given nobody signed in, when the sellers are read, then there are none and the API is not asked', () async {
    final sellers = await open(signedIn: false).read(mySellersProvider.future);

    expect(sellers, isEmpty);
    expect(api.requests, isEmpty);
  });

  test('given a seller chosen, when the app is opened again, then it is still the one acted in', () async {
    final container = open();
    await container.read(actingSellerProvider.notifier).choose('s-2');

    final again = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(again.dispose);

    expect(again.read(actingSellerProvider), 's-2');
  });
}
