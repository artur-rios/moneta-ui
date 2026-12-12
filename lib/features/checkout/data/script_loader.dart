import 'dart:async';

import 'script_injector_stub.dart'
    if (dart.library.js_interop) 'script_injector_web.dart'
    as platform;

/// A payment company's browser library could not be loaded: blocked, offline, or refused by the page's policy.
class ScriptLoadException implements Exception {
  const ScriptLoadException(this.message);

  final String message;

  @override
  String toString() => 'ScriptLoadException: $message';
}

/// Adds a `<script>` to the page and completes when it has run.
abstract interface class ScriptInjector {
  Future<void> inject(Uri source);
}

/// Loads a payment company's browser library on demand (IR-15): only the pages that need it ask, the library comes
/// from the company's own address (which the page's Content Security Policy allows on those pages alone), and each
/// address is loaded at most once per page. The bridges that talk to a library sit behind interfaces in the feature
/// that uses them, and reach the library only after this has loaded it.
class ScriptLoader {
  ScriptLoader([ScriptInjector? injector])
    : _injector = injector ?? platform.createInjector();

  final ScriptInjector _injector;
  final Map<Uri, Future<void>> _loads = {};

  Future<void> load(Uri source) {
    if (source.scheme != 'https') {
      return Future.error(
        ArgumentError.value(
          source,
          'source',
          'a payment library is loaded over HTTPS only',
        ),
      );
    }

    return _loads[source] ??= _injector.inject(source).catchError((
      Object error,
      StackTrace stack,
    ) {
      // A failed load is forgotten, so the page can try again.
      unawaited(_loads.remove(source));
      Error.throwWithStackTrace(error, stack);
    });
  }
}
