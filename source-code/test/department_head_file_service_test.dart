import 'dart:typed_data';
import 'helpers/department_head_file_fakes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msar1/features/department_head/department_head_file_service.dart';

void main() {
  test('cancelled selection returns no file', () async {
    final picker = TestPicker();
    final files = DepartmentHeadFileService(picker: picker);
    expect(await files.pick(), isNull);
    expect(picker.allowed, containsAll(['pdf', 'docx', 'webp']));
  });
  test('oversized file is rejected before reading bytes', () async {
    final file = TestPickedFile(
      'large.pdf',
      [],
      reportedSize: DepartmentHeadFileService.maxBytes + 1,
    );
    final files = DepartmentHeadFileService(
      picker: TestPicker()..selected = file,
    );
    await expectLater(
      files.pick(),
      throwsA(isA<DepartmentHeadFileException>()),
    );
    expect(file.chunksRead, 0);
  });
  test(
    'unknown length stream is capped even when metadata omits size',
    () async {
      final file = TestPickedFile('large.pdf', [
        Uint8List(DepartmentHeadFileService.maxBytes),
        Uint8List(1),
        Uint8List(10),
      ]);
      final files = DepartmentHeadFileService(
        picker: TestPicker()..selected = file,
      );
      await expectLater(
        files.pick(),
        throwsA(isA<DepartmentHeadFileException>()),
      );
      expect(file.chunksRead, 2);
    },
  );
  test('empty and unsupported files are rejected', () async {
    final picker = TestPicker()..selected = TestPickedFile('empty.pdf', []);
    final files = DepartmentHeadFileService(picker: picker);
    await expectLater(
      files.pick(),
      throwsA(isA<DepartmentHeadFileException>()),
    );
    picker.selected = TestPickedFile('script.exe', [
      Uint8List.fromList([1]),
    ]);
    await expectLater(
      files.pick(),
      throwsA(isA<DepartmentHeadFileException>()),
    );
  });
  test('valid file preserves selected bytes and Arabic filename', () async {
    final picker = TestPicker()
      ..selected = TestPickedFile('وثيقة.PDF', [
        Uint8List.fromList([37, 80]),
        Uint8List.fromList([68, 70]),
      ]);
    final result = await DepartmentHeadFileService(picker: picker).pick();
    expect(result!.name, 'وثيقة.PDF');
    expect(result.bytes, [37, 80, 68, 70]);
  });
  test(
    'saving uses downloaded bytes without re-fetching a public URL',
    () async {
      final picker = TestPicker();
      final files = DepartmentHeadFileService(picker: picker);
      expect(await files.save([37, 80, 68, 70], '../../تقرير.pdf'), true);
      expect(picker.savedName, 'تقرير.pdf');
      expect(picker.savedMime, 'application/pdf');
      expect(picker.savedBytes, [37, 80, 68, 70]);
      picker.saveResult = null;
      expect(await files.save([1], 'copy.png'), false);
    },
  );
  test(
    'browser download null result means download started, not cancellation',
    () async {
      final picker = TestPicker()..saveResult = null;
      final files = DepartmentHeadFileService(
        picker: picker,
        browserDownloads: true,
      );
      expect(await files.save([1, 2, 3], 'document.pdf'), true);
    },
  );
}
