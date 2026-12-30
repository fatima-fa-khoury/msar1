import '../widgets/department_head_pagination.dart';
import '../widgets/department_head_section_header.dart';
import '../widgets/department_head_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../features/department_head/department_head_file_service.dart';
import '../widgets/department_head_attachment_form.dart';
import '../widgets/department_head_image_preview.dart';
import '../../features/department_head/department_head_details_provider.dart';
import '../widgets/department_head_card.dart';
import '../widgets/department_head_ui.dart';

class DepartmentHeadResourcesScreen extends StatefulWidget {
  const DepartmentHeadResourcesScreen({
    super.key,
    required this.provider,
    required this.attachments,
    this.tokenId,
    this.files,
  });
  final DepartmentHeadDetailsProvider provider;
  final bool attachments;
  final String? tokenId;
  final DepartmentHeadFileService? files;
  @override
  State<DepartmentHeadResourcesScreen> createState() =>
      _DepartmentHeadResourcesScreenState();
}

class _DepartmentHeadResourcesScreenState
    extends State<DepartmentHeadResourcesScreen> {
  late final files = widget.files ?? DepartmentHeadFileService();
  Map<String, dynamic> result = {};
  bool busy = false;
  String? error;
  int page = 1;
  String? selectedToken;
  List get branches =>
      widget.provider.transaction['execution_tokens'] as List? ?? [];
  String get endpoint =>
      '/transactions/${widget.provider.id}/${widget.attachments ? 'attachments' : 'contact-logs'}';
  @override
  void initState() {
    super.initState();
    selectedToken = widget.tokenId;
    if (selectedToken == null && branches.length == 1) {
      selectedToken = '${branches.first['id']}';
    }
    load();
  }

  Future<void> load() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final value = await widget.provider.service.request(
        endpoint,
        query: {'page': '$page'},
      );
      if (mounted) setState(() => result = value);
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> contact() async {
    if (branches.isNotEmpty && selectedToken == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('اختر فرع التنفيذ أولاً')));
      return;
    }
    final notes = TextEditingController();
    String type = 'phone', status = 'answered';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تسجيل تواصل مع المواطن'),
            content: SizedBox(
              width: 460,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: type,
                      decoration: const InputDecoration(
                        labelText: 'وسيلة التواصل',
                      ),
                      items: [
                        for (final v in [
                          'phone',
                          'sms',
                          'in_person',
                          'email',
                          'other',
                        ])
                          DropdownMenuItem(
                            value: v,
                            child: Text(headStatus(v)),
                          ),
                      ],
                      onChanged: (v) => update(() => type = v!),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      initialValue: status,
                      decoration: const InputDecoration(
                        labelText: 'نتيجة التواصل',
                      ),
                      items: [
                        for (final v in [
                          'answered',
                          'no_answer',
                          'unreachable',
                          'declined',
                        ])
                          DropdownMenuItem(
                            value: v,
                            child: Text(
                              v == 'declined' ? 'رفض التواصل' : headStatus(v),
                            ),
                          ),
                      ],
                      onChanged: (v) => update(() => status = v!),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: notes,
                      maxLines: 4,
                      maxLength: 2000,
                      decoration: const InputDecoration(
                        labelText: 'الملاحظات (اختياري)',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('تراجع'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('حفظ التواصل'),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed == true && mounted) {
      final ok = await widget.provider.command('contact-logs', {
        'contact_type': type,
        'response_status': status,
        if (notes.text.trim().isNotEmpty) 'notes': notes.text.trim(),
      }, tokenId: selectedToken);
      if (mounted) {
        if (ok) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('تم حفظ سجل التواصل')));
          await load();
        } else {
          setState(() => error = widget.provider.error);
        }
      }
    }
    notes.dispose();
  }

  Future<void> upload() async {
    if (busy || widget.provider.isLocked) return;
    final uploaded = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      isDismissible: false,
      enableDrag: false,
      constraints: const BoxConstraints(maxWidth: 720),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: DepartmentHeadAttachmentForm(
          provider: widget.provider,
          files: files,
          tokenId: selectedToken,
        ),
      ),
    );
    if (uploaded == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم رفع المرفق وتحديث المعاملة')),
      );
      page = 1;
      await load();
    }
  }

  String attachmentName(Map item) => DepartmentHeadFileService.safeName(
    '${item['original_name'] ?? item['original_filename'] ?? item['file_name'] ?? item['filename'] ?? item['name'] ?? 'attachment-${item['id']}'}',
  );

  String? attachmentMime(Map item) =>
      (item['mime_type'] ?? item['content_type']) as String?;

  Future<void> download(Map item, {bool preview = false}) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final bytes = await widget.provider.service.download(
        '/transactions/${widget.provider.id}/attachments/${item['id']}/download',
      );
      if (!mounted) return;
      final name = attachmentName(item);
      Future<bool> save() =>
          files.save(bytes, name, mimeType: attachmentMime(item));
      if (preview) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => Directionality(
            textDirection: TextDirection.rtl,
            child: DepartmentHeadImagePreview(
              name: name,
              bytes: Uint8List.fromList(bytes),
              onSave: save,
            ),
          ),
        );
      } else {
        final saved = await save();
        if (saved && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                kIsWeb ? 'تم إرسال الملف إلى التنزيلات' : 'تم حفظ الملف',
              ),
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'تعذّر تنزيل المرفق أو حفظه. تحقق من اتصالك وصلاحية الوصول، ثم أعد المحاولة.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.provider,
    builder: (context, _) => DepartmentHeadPage(
      title: widget.attachments ? 'مرفقات المعاملة' : 'سجل التواصل',
      navigationLocked:
          widget.provider.hasPending || widget.provider.isSubmitting,
      actions: const <Widget>[],
      child: ListView(
        padding: departmentHeadPagePadding(context),
        children: [
          DepartmentHeadSectionHeader(
            title: widget.attachments
                ? 'وثائق المعاملة ومرفقاتها'
                : 'سجل التواصل مع المواطن',
            subtitle:
                'المعاملة ${widget.provider.transaction['tracking_number'] ?? '—'} • ${widget.attachments ? 'استعرض الوثائق أو أضف مرفقاً جديداً.' : 'وثّق وسيلة التواصل والنتيجة والملاحظات.'}',
          ),
          DepartmentHeadCard(
            title: widget.attachments
                ? 'الوثائق والمرفقات'
                : 'تواصل موثّق مع المواطن',
            icon: widget.attachments ? Icons.attach_file : Icons.forum_outlined,
            trailing: IconButton(
              tooltip: 'تحديث',
              onPressed: busy ? null : load,
              icon: const Icon(Icons.refresh),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (branches.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedToken,
                      decoration: const InputDecoration(
                        labelText: 'فرع التنفيذ',
                      ),
                      items: [
                        for (final branch in branches)
                          DropdownMenuItem(
                            value: '${branch['id']}',
                            child: Text(
                              '${branch['department_name'] ?? branch['id']}',
                            ),
                          ),
                      ],
                      onChanged: widget.provider.isLocked
                          ? null
                          : (value) => setState(() => selectedToken = value),
                    ),
                  ),
                if (widget.attachments) ...[
                  const DepartmentHeadNotice(
                    title: 'وثائق المعاملة في مكان واحد',
                    message:
                        'أضف المرفقات بتصنيف واضح، أو احفظ نسخة من الملفات المتاحة. يمكنك معاينة الصور قبل تنزيلها.',
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FilledButton.icon(
                      onPressed: busy || widget.provider.isLocked
                          ? null
                          : upload,
                      icon: const Icon(Icons.upload_file_outlined),
                      label: const Text('إضافة مرفق'),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                if (!widget.attachments)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FilledButton.icon(
                      onPressed: busy || widget.provider.isLocked
                          ? null
                          : contact,
                      icon: const Icon(Icons.add),
                      label: const Text('تسجيل تواصل'),
                    ),
                  ),
                if (busy || widget.provider.isSubmitting)
                  const LinearProgressIndicator(),
                if (error != null)
                  DepartmentHeadNotice(
                    title: 'تعذّر إكمال الطلب',
                    message: error!,
                    isError: true,
                    onRetry: load,
                  ),
                if (widget.provider.error != null &&
                    !widget.provider.hasPending &&
                    widget.provider.error != error)
                  DepartmentHeadNotice(
                    title: 'تعذّر تحديث المعاملة',
                    message: widget.provider.error!,
                    isError: true,
                    onRetry: widget.provider.isLoading
                        ? null
                        : () => widget.provider.load(),
                  ),
                if (widget.provider.hasPending)
                  DepartmentHeadNotice(
                    title: 'عملية بانتظار تأكيد النتيجة',
                    message:
                        'أعد المحاولة بالبيانات نفسها قبل تسجيل إجراء جديد.',
                    onRetry: widget.provider.isSubmitting
                        ? null
                        : () async {
                            await widget.provider.retry();
                            if (mounted) load();
                          },
                  ),
                if (!busy && (result['data'] as List? ?? []).isEmpty)
                  DepartmentHeadEmpty(
                    title: widget.attachments
                        ? 'لا توجد مرفقات'
                        : 'لا يوجد تواصل مسجّل',
                    icon: widget.attachments
                        ? Icons.attach_file
                        : Icons.chat_bubble_outline,
                  ),
                for (final item in result['data'] as List? ?? [])
                  widget.attachments
                      ? ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          leading: const CircleAvatar(
                            child: Icon(Icons.description_outlined),
                          ),
                          title: Text(
                            attachmentName(item as Map),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${headStatus(item['category'])}\n${headDate(item['created_at'])}',
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (DepartmentHeadFileService.isImage(
                                attachmentName(item),
                                attachmentMime(item),
                              ))
                                IconButton(
                                  tooltip: 'معاينة الصورة',
                                  onPressed: busy
                                      ? null
                                      : () => download(item, preview: true),
                                  icon: const Icon(Icons.visibility_outlined),
                                ),
                              IconButton(
                                tooltip: 'تنزيل المرفق',
                                onPressed: busy ? null : () => download(item),
                                icon: const Icon(Icons.download_outlined),
                              ),
                            ],
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: DepartmentHeadFields({
                            'وسيلة التواصل': headStatus(item['contact_type']),
                            'النتيجة': item['response_status'] == 'declined'
                                ? 'رفض التواصل'
                                : headStatus(item['response_status']),
                            'الملاحظات': item['notes'],
                            'التاريخ': headDate(item['created_at']),
                          }),
                        ),
                DepartmentHeadPagination(
                  page: page,
                  lastPage: result['last_page'] as int? ?? 1,
                  total: result['total'] as int?,
                  itemLabel: 'سجل',
                  busy: busy,
                  onPage: (value) {
                    setState(() => page = value);
                    load();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
