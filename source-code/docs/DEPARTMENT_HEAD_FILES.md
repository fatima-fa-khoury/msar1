# جرد ملفات رئيس القسم

المقارنة مع original/msar1-main/source-code/lib. المصدر الأصلي محفوظ دون تعديل.

## ملفات من الأصل تغيرت في النسخة المحلية

- `lib/main.dart`
- `lib/core/models/department_head/approve_stage_request_model.dart`

تعديل main.dart يضيف فرع رئيس القسم، واستعادة جلسته، ويمرّر ApiClient الموجود لخدمته. ملفات النافذة الواحدة والثيم الأصلي وخدمة الاتصال الأصلية مطابقة للمصدر. لم يُضف ملف main آخر.

تعديل approve_stage_request_model.dart في النسخة المحلية يقتصر على initializing formal وتنسيق النموذج لإزالة ملاحظة التحليل؛ لم يتغير محتوى طلب اعتماد المرحلة. قائمة ملفات تنظيف الملاحظات محفوظة في docs/LINT_CLEANUP_CHANGED_FILES.json.

## ملفات Dart الجديدة

- `lib/core/models/department_head/attachment_file_model.dart`
- `lib/core/models/department_head/department_head_details_model.dart`
- `lib/core/models/department_head/pending_command_model.dart`
- `lib/core/models/department_head/review_choice_model.dart`
- `lib/core/theme/department_head_theme.dart`
- `lib/core/theme/geometric_background.dart`
- `lib/features/department_head/department_head_details_provider.dart`
- `lib/features/department_head/department_head_directory_provider.dart`
- `lib/features/department_head/department_head_file_service.dart`
- `lib/features/department_head/department_head_provider.dart`
- `lib/features/department_head/department_head_push_provider.dart`
- `lib/features/department_head/department_head_service.dart`
- `lib/screens/department_head_screens/department_head_citizen_screen.dart`
- `lib/screens/department_head_screens/department_head_decision_screen.dart`
- `lib/screens/department_head_screens/department_head_directory_screen.dart`
- `lib/screens/department_head_screens/department_head_home_screen.dart`
- `lib/screens/department_head_screens/department_head_notifications_screen.dart`
- `lib/screens/department_head_screens/department_head_profile_screen.dart`
- `lib/screens/department_head_screens/department_head_resources_screen.dart`
- `lib/screens/department_head_screens/department_head_review_screen.dart`
- `lib/screens/department_head_screens/department_head_transaction_details_screen.dart`
- `lib/screens/widgets/department_head_attachment_form.dart`
- `lib/screens/widgets/department_head_card.dart`
- `lib/screens/widgets/department_head_deadline_card.dart`
- `lib/screens/widgets/department_head_filters.dart`
- `lib/screens/widgets/department_head_governance_history.dart`
- `lib/screens/widgets/department_head_image_preview.dart`
- `lib/screens/widgets/department_head_page.dart`
- `lib/screens/widgets/department_head_pagination.dart`
- `lib/screens/widgets/department_head_push_settings.dart`
- `lib/screens/widgets/department_head_search_filter_panel.dart`
- `lib/screens/widgets/department_head_section_header.dart`
- `lib/screens/widgets/department_head_shell.dart`
- `lib/screens/widgets/department_head_stage_progress.dart`
- `lib/screens/widgets/department_head_summary_card.dart`
- `lib/screens/widgets/department_head_timeline_item.dart`
- `lib/screens/widgets/department_head_tracking_number.dart`
- `lib/screens/widgets/department_head_transactions_table.dart`
- `lib/screens/widgets/department_head_ui.dart`

## مصادر التصميم

- docs/DIAB_DESIGN_MATCH.md: مصدر كل عنصر مقتبس والتعديلات المرتبطة به.
- docs/DIAB_DESIGN_REFERENCE_HASHES.json: بصمات ملفات المصدر، وقد تأكد عدم تغييرها أثناء العمل.

## ملفات أخرى

- local/pubspec.yaml وpubspec.lock: إعدادات البيئة المحلية وتعريف الأصول والخطوط والاعتماديات؛ المستخدم أضاف file_picker 13.6.3 سابقاً. لم تُنسخ اعتماديات أو منصات مشروع diab.
- local/assets: نسخة من حزمة الهوية؛ الصور والخطوط مطابقة أيضاً لمشروع diab.
- local/test: اختبارات الميزة والتنقّل والفلاتر.
- local/ui_previews: معاينات واجهة من بيانات اختبارية.
- local/README.md: التشغيل وحدود المتاح.
- docs/DEPARTMENT_HEAD_API_AR.md: نسخة مرجعية من دليل API المستخدم.
- CHANGES.md: تاريخ التعديلات.
