import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';

final class TestPickedFile extends PlatformFile {
  TestPickedFile(this.name, this.chunks, {this.reportedSize});
  @override
  final String name;
  final List<Uint8List> chunks;
  final int? reportedSize;
  int chunksRead = 0;
  @override
  Uri get uri => Uri.parse('memory:test');
  @override
  Never get xFile => throw UnsupportedError('not used');
  @override
  int? lengthSync() => reportedSize;
  @override
  Future<int?> length() async => reportedSize;
  @override
  Future<Uint8List> readAsBytes() async =>
      throw UnsupportedError('stream required');
  @override
  Stream<Uint8List> readAsByteStream() async* {
    for (final chunk in chunks) {
      chunksRead++;
      yield chunk;
    }
  }
}

class TestPicker extends FilePickerPlatform {
  PlatformFile? selected;
  List<String>? allowed;
  String? savedName, savedMime;
  Uint8List? savedBytes;
  Uri? saveResult = Uri.parse('file:///saved/report.pdf');
  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    allowed = allowedExtensions;
    return selected;
  }

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    savedName = fileName;
    savedBytes = bytes;
    savedMime = mimeType;
    return saveResult;
  }
}
