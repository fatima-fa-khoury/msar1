import 'package:flutter/material.dart';
import '../../core/models/department_head/attachment_file_model.dart';
import '../../core/theme/department_head_theme.dart';
import '../../features/department_head/department_head_details_provider.dart';
import '../../features/department_head/department_head_file_service.dart';
import 'department_head_ui.dart';

class DepartmentHeadAttachmentForm extends StatefulWidget {
  const DepartmentHeadAttachmentForm({
    super.key,
    required this.provider,
    required this.files,
    this.tokenId,
  });
  final DepartmentHeadDetailsProvider provider;
  final DepartmentHeadFileService files;
  final String? tokenId;

  @override
  State<DepartmentHeadAttachmentForm> createState() =>
      _DepartmentHeadAttachmentFormState();
}

class _DepartmentHeadAttachmentFormState
    extends State<DepartmentHeadAttachmentForm> {
  final form = GlobalKey<FormState>();
  final notes = TextEditingController();
  DepartmentHeadAttachmentFile? file;
  String category = 'document';
  String? tokenId;
  String? error;
  bool picking = false;
  List get branches =>
      widget.provider.transaction['execution_tokens'] as List? ?? [];

  @override
  void initState() {
    super.initState();
    tokenId = widget.tokenId;
    if (tokenId == null && branches.length == 1) {
      tokenId = '${branches.first['id']}';
    }
  }

  @override
  void dispose() {
    notes.dispose();
    super.dispose();
  }

  Future<void> pick() async {
    if (picking || widget.provider.isLocked) return;
    setState(() {
      picking = true;
      error = null;
    });
    try {
      final selected = await widget.files.pick();
      if (mounted && selected != null) setState(() => file = selected);
    } on DepartmentHeadFileException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => error = 'تعذّرت قراءة الملف. حاول اختياره من جديد.');
      }
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    final selected = file;
    if (selected == null) {
      setState(() => error = 'اختر الملف الذي تريد إرفاقه أولاً.');
      return;
    }
    setState(() => error = null);
    final ok = await widget.provider.upload(
      selected.bytes,
      selected.name,
      category,
      notes.text,
      tokenId: tokenId,
    );
    if (ok && mounted) Navigator.pop(context, true);
  }

  Future<void> retry() async {
    final ok = await widget.provider.retry();
    if (ok && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.provider,
    builder: (context, _) {
      final locked = picking || widget.provider.isLocked;
      final pending = widget.provider.hasPending;
      return PopScope(
        canPop: !picking && !widget.provider.isSubmitting && !pending,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              24,
              8,
              24,
              24 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.upload_file_outlined,
                        color: DepartmentHeadColors.forest,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'إضافة مرفق للمعاملة',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'إغلاق',
                        onPressed:
                            picking || widget.provider.isSubmitting || pending
                            ? null
                            : () => Navigator.pop(context, false),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'أرفق الوثيقة المناسبة وحدّد تصنيفها لتسهيل مراجعتها.',
                    style: TextStyle(color: DepartmentHeadColors.muted),
                  ),
                  const SizedBox(height: 24),
                  if (widget.provider.isSubmitting) ...[
                    const LinearProgressIndicator(),
                    const SizedBox(height: 16),
                    const Text('جارٍ إرسال المرفق والتحقق من نتيجة الحفظ…'),
                    const SizedBox(height: 16),
                  ],
                  if (error != null || widget.provider.error != null)
                    DepartmentHeadNotice(
                      title: pending
                          ? 'لم يتم تأكيد نتيجة الرفع'
                          : 'تعذّر إكمال الطلب',
                      message: error ?? widget.provider.error!,
                      isError: true,
                    ),
                  if (pending)
                    DepartmentHeadNotice(
                      title: 'أعد محاولة المرفق نفسه',
                      message:
                          'نحتفظ بالملف وبياناته للتحقق من نتيجة العملية دون إنشاء مرفق مكرر.',
                    ),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: DepartmentHeadColors.canvas,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: DepartmentHeadColors.border),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          file == null
                              ? Icons.cloud_upload_outlined
                              : Icons.description_outlined,
                          size: 36,
                          color: DepartmentHeadColors.forestSoft,
                        ),
                        const SizedBox(height: 12),
                        if (file != null) ...[
                          Text(
                            file!.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            file!.sizeLabel,
                            style: const TextStyle(
                              fontSize: 12,
                              color: DepartmentHeadColors.muted,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        OutlinedButton.icon(
                          onPressed: locked ? null : pick,
                          icon: const Icon(Icons.folder_open_outlined),
                          label: Text(
                            picking
                                ? 'جارٍ قراءة الملف…'
                                : file == null
                                ? 'اختيار ملف'
                                : 'تغيير الملف',
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'PDF، JPG، JPEG، PNG، WebP، DOCX • حتى 10 ميغابايت',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: DepartmentHeadColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(
                      labelText: 'تصنيف المرفق *',
                    ),
                    items: [
                      for (final value in [
                        'identity',
                        'document',
                        'missing_requirement',
                        'stage_output',
                      ])
                        DropdownMenuItem(
                          value: value,
                          child: Text(headStatus(value)),
                        ),
                    ],
                    onChanged: locked
                        ? null
                        : (value) => setState(() => category = value!),
                  ),
                  if (branches.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      initialValue: tokenId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'فرع التنفيذ *',
                      ),
                      items: [
                        for (final branch in branches)
                          DropdownMenuItem(
                            value: '${branch['id']}',
                            child: Text(
                              '${branch['department_name'] ?? branch['id']}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: locked
                          ? null
                          : (value) => setState(() => tokenId = value),
                      validator: (value) =>
                          value == null ? 'اختر فرع التنفيذ' : null,
                    ),
                  ],
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: notes,
                    enabled: !locked,
                    maxLines: 3,
                    maxLength: 2000,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات (اختياري)',
                      alignLabelWithHint: true,
                    ),
                    validator: (value) => (value?.trim().length ?? 0) > 2000
                        ? 'الحد الأقصى 2000 حرف'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      if (!pending)
                        OutlinedButton(
                          onPressed: picking || widget.provider.isSubmitting
                              ? null
                              : () => Navigator.pop(context, false),
                          child: const Text('تراجع'),
                        ),
                      FilledButton.icon(
                        onPressed: pending
                            ? widget.provider.isSubmitting
                                  ? null
                                  : retry
                            : locked
                            ? null
                            : submit,
                        icon: Icon(
                          pending ? Icons.refresh : Icons.upload_outlined,
                        ),
                        label: Text(
                          widget.provider.isSubmitting
                              ? 'جارٍ الحفظ…'
                              : pending
                              ? 'إعادة المحاولة بنفس الملف'
                              : 'رفع المرفق',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
