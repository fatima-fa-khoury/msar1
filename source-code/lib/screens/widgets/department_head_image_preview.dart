import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'department_head_ui.dart';

class DepartmentHeadImagePreview extends StatefulWidget {
  const DepartmentHeadImagePreview({
    super.key,
    required this.name,
    required this.bytes,
    required this.onSave,
  });
  final String name;
  final Uint8List bytes;
  final Future<bool> Function() onSave;
  @override
  State<DepartmentHeadImagePreview> createState() =>
      _DepartmentHeadImagePreviewState();
}

class _DepartmentHeadImagePreviewState
    extends State<DepartmentHeadImagePreview> {
  bool saving = false;
  String? error;
  Future<void> save() async {
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final saved = await widget.onSave();
      if (saved && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              kIsWeb ? 'تم إرسال الملف إلى التنزيلات' : 'تم حفظ الملف',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => error = 'تعذّر حفظ الملف. حاول اختيار مكان آخر للحفظ.');
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: Dialog(
      child: SizedBox(
        width: 920,
        height: MediaQuery.sizeOf(context).height * .85,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'إغلاق',
                    onPressed: saving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              if (error != null)
                DepartmentHeadNotice(
                  title: 'تعذّر الحفظ',
                  message: error!,
                  isError: true,
                ),
              Expanded(
                child: Center(
                  child: InteractiveViewer(
                    minScale: .5,
                    maxScale: 5,
                    child: Image.memory(
                      widget.bytes,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const DepartmentHeadEmpty(
                        title: 'تعذّرت معاينة الصورة',
                        message: 'يمكنك تنزيل الملف وحفظه على جهازك.',
                        icon: Icons.broken_image_outlined,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.icon(
                  onPressed: saving ? null : save,
                  icon: const Icon(Icons.download_outlined),
                  label: Text(saving ? 'جارٍ الحفظ…' : 'حفظ الصورة'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
