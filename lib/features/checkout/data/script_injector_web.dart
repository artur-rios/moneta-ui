import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'script_loader.dart';

ScriptInjector createInjector() => const _DomInjector();

class _DomInjector implements ScriptInjector {
  const _DomInjector();

  @override
  Future<void> inject(Uri source) {
    final done = Completer<void>();
    final script = web.HTMLScriptElement()
      ..src = source.toString()
      ..async = true;
    script
      ..onload = ((web.Event _) => done.complete()).toJS
      ..onerror = ((web.Event _) => done.completeError(
        ScriptLoadException('$source did not load'),
      )).toJS;
    web.document.head!.appendChild(script);
    return done.future;
  }
}
