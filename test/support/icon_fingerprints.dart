import 'dart:io';

/// The logo files of the web app, pinned by size and fingerprint, so a test
/// that needs nothing outside this repository can tell the logo from Flutter's
/// placeholder (or from any other file put in its place).
///
/// The files come from the design system, Bifrost's `logos/moneta/dist`, and
/// are copied byte for byte. When the logo is regenerated and the new files
/// copied here, refresh [iconFingerprints] (between the markers below) with,
/// from the repository's root:
///
///     dart run test/support/icon_fingerprints.dart --write
///
/// Without `--write` it prints the table instead of rewriting this file.
void main(List<String> arguments) {
  final lines = StringBuffer();
  for (final path in iconPaths()) {
    final bytes = File(path).readAsBytesSync();
    lines.writeln(
      "  '$path': (length: ${bytes.length}, fnv: '${fingerprint(bytes)}'),",
    );
  }
  if (!arguments.contains('--write')) {
    stdout.write(lines);
    return;
  }
  final file = File('test/support/icon_fingerprints.dart');
  final source = file.readAsStringSync();
  const begin = '// BEGIN TABLE\n';
  const end = '  // END TABLE';
  final start = source.lastIndexOf(begin);
  final stop = source.lastIndexOf(end);
  file.writeAsStringSync(
    '${source.substring(0, start + begin.length)}$lines${source.substring(stop)}',
  );
}

/// Every file of the set, as a path from the repository's root.
List<String> iconPaths() => [
  for (final name in [
    'favicon.svg',
    'favicon.png',
    'favicon-16.png',
    'favicon-48.png',
    'apple-touch-icon.png',
    'icons/Icon-192.png',
    'icons/Icon-512.png',
    'icons/Icon-maskable-192.png',
    'icons/Icon-maskable-512.png',
  ])
    'web/$name',
  'assets/brand/mark.png',
  'assets/brand/2.0x/mark.png',
  'assets/brand/3.0x/mark.png',
];

/// 64-bit FNV-1a of [bytes], as 16 hex digits.
String fingerprint(List<int> bytes) {
  var hash = 0xcbf29ce484222325;
  for (final byte in bytes) {
    hash = (hash ^ byte) * 0x100000001b3;
  }
  String half(int value) =>
      (value & 0xffffffff).toRadixString(16).padLeft(8, '0');
  return '${half(hash >>> 32)}${half(hash)}';
}

/// The width and height a PNG's header (IHDR) declares.
(int, int) pngSize(List<int> bytes) {
  int word(int at) =>
      bytes[at] << 24 |
      bytes[at + 1] << 16 |
      bytes[at + 2] << 8 |
      bytes[at + 3];
  return (word(16), word(20));
}

/// Path to the file's length and [fingerprint].
final iconFingerprints = <String, ({int length, String fnv})>{
  // BEGIN TABLE
  'web/favicon.svg': (length: 695, fnv: 'e4a63e8977866e72'),
  'web/favicon.png': (length: 719, fnv: '73683538310297ca'),
  'web/favicon-16.png': (length: 437, fnv: '8d539effd637e600'),
  'web/favicon-48.png': (length: 1100, fnv: 'a0e749f96372c077'),
  'web/apple-touch-icon.png': (length: 2441, fnv: '07def0fa38a0cf6f'),
  'web/icons/Icon-192.png': (length: 3761, fnv: '3cda79a2c3601253'),
  'web/icons/Icon-512.png': (length: 10266, fnv: 'd7172e3fb8b193e6'),
  'web/icons/Icon-maskable-192.png': (length: 2374, fnv: '2008c2ccf45064ca'),
  'web/icons/Icon-maskable-512.png': (length: 6478, fnv: '5fc459fba1366049'),
  'assets/brand/mark.png': (length: 719, fnv: '73683538310297ca'),
  'assets/brand/2.0x/mark.png': (length: 1312, fnv: '76d854149665253c'),
  'assets/brand/3.0x/mark.png': (length: 1906, fnv: 'fff317206ddae4c2'),
  // END TABLE
};
