import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Non-secret preferences kept between visits, such as the seller last chosen (Technology Stack Document:
/// shared_preferences).
abstract interface class Preferences {
  String? read(String key);

  Future<void> write(String key, String value);
}

/// The browser's preferences, read once at startup and then from memory.
class SharedPreferencesStore implements Preferences {
  const SharedPreferencesStore(this._preferences);

  /// The keys the app keeps; shared_preferences reads no others.
  static const keys = {actingSellerKey, languageKey, themeModeKey};

  final SharedPreferencesWithCache _preferences;

  static Future<SharedPreferencesStore> open() async => SharedPreferencesStore(
    await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: keys),
    ),
  );

  @override
  String? read(String key) => _preferences.getString(key);

  @override
  Future<void> write(String key, String value) =>
      _preferences.setString(key, value);
}

/// Preferences that last as long as the app: the default until `main` opens the browser's, and the tests'.
class MemoryPreferences implements Preferences {
  final _values = <String, String>{};

  @override
  String? read(String key) => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}

/// The language the person chose with the switch (FR-EM-04): `pt` or `en`.
const languageKey = 'moneta.language';

/// The theme the person chose: `system`, `light` or `dark`.
const themeModeKey = 'moneta.theme';

/// The seller a member acts in, last chosen (FR-AU-04).
const actingSellerKey = 'moneta.actingSeller';

final preferencesProvider = Provider<Preferences>((ref) => MemoryPreferences());
