import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'save_file_stub.dart'
    if (dart.library.js_interop) 'save_file_web.dart'
    as platform;

/// Hands [text] to the person as a file named [name], of [mimeType]: a download in the browser. Overridden in tests.
final saveFileProvider =
    Provider<Future<void> Function(String name, String text, String mimeType)>(
      (ref) => platform.saveFile,
    );
