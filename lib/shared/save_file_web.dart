import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Downloads [text] as [name], through a blob and a link with the `download` attribute.
Future<void> saveFile(String name, String text, String mimeType) async {
  final blob = web.Blob([text.toJS].toJS, web.BlobPropertyBag(type: mimeType));
  final address = web.URL.createObjectURL(blob);
  final link = web.HTMLAnchorElement()
    ..href = address
    ..download = name;
  web.document.body!.appendChild(link);
  link.click();
  link.remove();
  web.URL.revokeObjectURL(address);
}
