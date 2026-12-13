import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/features/checkout/data/script_loader.dart';

class _FakeInjector implements ScriptInjector {
  final List<Uri> injected = [];
  final Map<Uri, Completer<void>> pending = {};

  @override
  Future<void> inject(Uri source) {
    injected.add(source);
    return (pending[source] = Completer<void>()).future;
  }
}

void main() {
  final stripe = Uri.parse('https://js.stripe.com/v3/');

  test('given a library not loaded, when two pages ask for it, then it is injected once', () async {
    final injector = _FakeInjector();
    final loader = ScriptLoader(injector);

    final first = loader.load(stripe);
    final second = loader.load(stripe);
    injector.pending[stripe]!.complete();
    await Future.wait([first, second]);

    expect(injector.injected, [stripe]);
  });

  test('given a library that failed to load, when asked again, then it is injected again', () async {
    final injector = _FakeInjector();
    final loader = ScriptLoader(injector);

    final failed = loader.load(stripe);
    injector.pending[stripe]!.completeError(
      const ScriptLoadException('blocked'),
    );
    await expectLater(failed, throwsA(isA<ScriptLoadException>()));
    final retried = loader.load(stripe);
    injector.pending[stripe]!.complete();
    await retried;

    expect(injector.injected, [stripe, stripe]);
  });

  test('given an address that is not HTTPS, when asked, then it is refused without injecting', () async {
    final injector = _FakeInjector();

    await expectLater(
      ScriptLoader(injector).load(Uri.parse('http://js.stripe.com/v3/')),
      throwsArgumentError,
    );
    expect(injector.injected, isEmpty);
  });
}
