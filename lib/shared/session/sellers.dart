import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../api.dart';
import '../preferences.dart';
import 'session_controller.dart';

/// A member's role in a seller (BR-05).
enum SellerRole { owner, admin, viewer }

/// A seller the signed-in person is a member of (FR-AU-04).
class SellerMembership {
  const SellerMembership({
    required this.id,
    required this.name,
    required this.country,
    required this.role,
    required this.active,
  });

  final String id;
  final String name;
  final String country;
  final SellerRole role;

  /// False while the platform admin has it suspended.
  final bool active;
}

/// The sellers the signed-in person is a member of, by name; none when nobody is signed in.
final mySellersProvider = FutureProvider.autoDispose<List<SellerMembership>>((
  ref,
) async {
  if (ref.watch(sessionProvider) == null) {
    return const [];
  }
  final response = await ref.watch(apiProvider).me.meSellers();
  return [
    for (final seller
        in response.data?.sellers ?? const <api.SellerMembershipQueryOutput>[])
      if (seller.sellerId != null && seller.name != null)
        SellerMembership(
          id: seller.sellerId!,
          name: seller.name!,
          country: seller.country ?? '',
          role: switch (seller.role) {
            api.MemberRole.owner => SellerRole.owner,
            api.MemberRole.admin => SellerRole.admin,
            _ => SellerRole.viewer,
          },
          active: seller.state != api.SellerState.suspended,
        ),
  ];
});

/// The seller the person acts in, last chosen, kept between visits (FR-AU-04, UC-02 AF-07).
final actingSellerProvider = NotifierProvider<ActingSellerController, String?>(
  ActingSellerController.new,
);

class ActingSellerController extends Notifier<String?> {
  @override
  String? build() => ref.read(preferencesProvider).read(actingSellerKey);

  Future<void> choose(String sellerId) async {
    state = sellerId;
    await ref.read(preferencesProvider).write(actingSellerKey, sellerId);
  }
}
