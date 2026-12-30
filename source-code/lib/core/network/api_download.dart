import 'dart:typed_data';

class ApiDownload {
  const ApiDownload(this.bytes, {this.fileName, this.contentType});
  final Uint8List bytes;
  final String? fileName;
  final String? contentType;

  static String? dispositionFileName(String? value) {
    if (value == null) return null;
    final extended = RegExp(
      r"(?:^|;)\s*filename\*\s*=\s*([^;]+)",
      caseSensitive: false,
    ).firstMatch(value);
    if (extended != null) {
      final encoded = extended
          .group(1)!
          .trim()
          .replaceAll(RegExp(r'^"|"$'), '');
      final parts = RegExp(
        r"^utf-8'[^']*'(.*)$",
        caseSensitive: false,
      ).firstMatch(encoded);
      if (parts != null) {
        try {
          final name = Uri.decodeComponent(parts.group(1)!);
          if (name.trim().isNotEmpty) return name;
        } on FormatException {
          // Fall back to the ordinary filename if the extended value is invalid.
        } on ArgumentError {
          // Uri.decodeComponent rejects malformed percent escapes.
        }
      }
    }
    final ordinary = RegExp(
      r'''(?:^|;)\s*filename\s*=\s*(?:"([^"]*)"|([^;]*))''',
      caseSensitive: false,
    ).firstMatch(value);
    final name = (ordinary?.group(1) ?? ordinary?.group(2))?.trim();
    return name == null || name.isEmpty ? null : name;
  }
}
