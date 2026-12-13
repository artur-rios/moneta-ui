import 'script_loader.dart';

/// Outside a browser (the unit tests' VM) there is no page to add a script to.
ScriptInjector createInjector() => const _NoPageInjector();

class _NoPageInjector implements ScriptInjector {
  const _NoPageInjector();

  @override
  Future<void> inject(Uri source) => Future.error(
    const ScriptLoadException('there is no page to load a script into'),
  );
}
