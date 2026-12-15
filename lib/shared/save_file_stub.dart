/// No platform but the browser saves files yet: the Android build gets its own when it comes (NFR-24).
Future<void> saveFile(String name, String text, String mimeType) async =>
    throw UnsupportedError('Saving a file is only supported in the browser.');
