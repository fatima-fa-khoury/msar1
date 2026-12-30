import 'dart:typed_data';

class DepartmentHeadAttachmentFile {
  const DepartmentHeadAttachmentFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  String get extension => name.split('.').last.toLowerCase();
  int get size => bytes.length;
  String get sizeLabel => size < 1024
      ? '$size بايت'
      : size < 1024 * 1024
      ? '${(size / 1024).toStringAsFixed(1)} كيلوبايت'
      : '${(size / (1024 * 1024)).toStringAsFixed(1)} ميغابايت';
}
