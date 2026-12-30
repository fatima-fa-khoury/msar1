import '../widgets/department_head_pagination.dart';
import '../widgets/department_head_section_header.dart';
import '../widgets/department_head_page.dart';
import 'package:flutter/material.dart';
import '../../features/department_head/department_head_service.dart';
import '../../features/department_head/department_head_push_provider.dart';
import '../widgets/department_head_push_settings.dart';
import '../widgets/department_head_card.dart';
import '../widgets/department_head_ui.dart';

class DepartmentHeadNotificationsScreen extends StatefulWidget {
  const DepartmentHeadNotificationsScreen({
    super.key,
    required this.service,
    required this.onOpenTransaction,
    this.push,
  });
  final DepartmentHeadService service;
  final Future<void> Function(dynamic) onOpenTransaction;
  final DepartmentHeadPushProvider? push;
  @override
  State<DepartmentHeadNotificationsScreen> createState() =>
      _DepartmentHeadNotificationsScreenState();
}

class _DepartmentHeadNotificationsScreenState
    extends State<DepartmentHeadNotificationsScreen> {
  Map<String, dynamic> result = {};
  int page = 1;
  bool busy = false, unread = false;
  String? error;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final value = await widget.service.request(
        '/notifications',
        query: {'page': '$page', 'per_page': '25', if (unread) 'unread': '1'},
      );
      if (mounted) setState(() => result = value);
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> read(Map item) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (item['read_at'] == null) {
        await widget.service.request(
          '/notifications/${item['id']}/read',
          body: {},
        );
      }
      final payload = item['data'] as Map? ?? {};
      final id = payload['transaction_id'] ?? item['transaction_id'];
      if (id != null && mounted) await widget.onOpenTransaction(id);
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) {
        setState(() => busy = false);
        if (error == null) await load();
      }
    }
  }

  @override
  Widget build(BuildContext context) => DepartmentHeadPage(
    title: 'الإشعارات',
    actions: const <Widget>[],
    child: ListView(
      padding: departmentHeadPagePadding(context),
      children: [
        const DepartmentHeadSectionHeader(
          title: 'الإشعارات والمتابعة',
          subtitle: 'تابع المستجدات وافتح المعاملة للاطلاع على حالتها الحالية.',
        ),
        if (widget.push != null)
          DepartmentHeadPushSettings(provider: widget.push!),
        DepartmentHeadCard(
          title: 'مركز الإشعارات',
          icon: Icons.notifications_outlined,
          trailing: IconButton(
            tooltip: 'تحديث',
            onPressed: busy ? null : load,
            icon: const Icon(Icons.refresh),
          ),
          child: Column(
            children: [
              Wrap(
                spacing: 16,
                children: [
                  FilterChip(
                    label: const Text('غير المقروء فقط'),
                    selected: unread,
                    onSelected: busy
                        ? null
                        : (v) {
                            unread = v;
                            page = 1;
                            load();
                          },
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () async {
                            setState(() {
                              busy = true;
                              error = null;
                            });
                            try {
                              await widget.service.request(
                                '/notifications/read-all',
                                body: {},
                              );
                            } catch (e) {
                              if (mounted) setState(() => error = '$e');
                            } finally {
                              if (mounted) {
                                setState(() => busy = false);
                                if (error == null) load();
                              }
                            }
                          },
                    child: const Text('تحديد الكل كمقروء'),
                  ),
                ],
              ),
              if (busy) const LinearProgressIndicator(),
              if (error != null)
                DepartmentHeadNotice(
                  title: 'تعذّر تحميل الإشعارات',
                  message: error!,
                  isError: true,
                  onRetry: load,
                ),
              if (!busy && (result['data'] as List? ?? []).isEmpty)
                const DepartmentHeadEmpty(
                  title: 'لا توجد إشعارات',
                  icon: Icons.notifications_none,
                ),
              for (final item in result['data'] as List? ?? [])
                Builder(
                  builder: (context) {
                    final data = item['data'] as Map? ?? {};
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 8,
                      ),
                      leading: CircleAvatar(
                        child: Icon(
                          item['read_at'] == null
                              ? Icons.mark_email_unread_outlined
                              : Icons.drafts_outlined,
                        ),
                      ),
                      title: Text(
                        '${data['title'] ?? item['title'] ?? 'تحديث على معاملة'}',
                      ),
                      subtitle: Text(
                        '${data['message'] ?? data['body'] ?? ''}\n${headDate(item['created_at'])}',
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_left),
                      onTap: busy ? null : () => read(item as Map),
                    );
                  },
                ),
              const SizedBox(height: 16),
              DepartmentHeadPagination(
                page: page,
                lastPage: result['last_page'] as int? ?? 1,
                total: result['total'] as int?,
                pageSize: result['per_page'] as int? ?? 25,
                itemCount: (result['data'] as List? ?? []).length,
                itemLabel: 'إشعار',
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
  );
}
