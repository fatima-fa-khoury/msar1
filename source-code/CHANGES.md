# سجل العمل — رئيس القسم

## 2026-12-28 — اعتماد وتحويل واضح ومراجعة بقية الإجراءات

- توحيد اسم زر الاعتماد اليدوي إلى «اعتماد وتحويل للقسم التالي» في التفاصيل والمراجعة ونموذج القرار، مع الحفاظ على المعنى الصحيح للمسارات التلقائية والمتوازية.
- عرض اختيار القسم مباشرة، واستبدال قائمة نوع الاعتماد بخيارين ظاهرين: التحويل للقسم التالي أو إنجاز نهائي بدون تحويل. تأكيد التحويل يذكر اسم القسم، والإنجاز النهائي يوضّح عدم التحويل.
- اختصار عنوان نموذج القرار على الموبايل لإبراز الحقول، وتثبيت أزرار التأكيد والتراجع أسفل نموذج القرار أثناء التمرير. إضافة bottomBar اختيارية لغلاف رئيس القسم فقط.
- نقل زر فتح مراجعة الموظف في تفاصيل المعاملة إلى ما قبل الملخص الطويل. مراجعة مواضع إجراءات القوائم والبحث والمرفقات والتواصل والإشعارات؛ التفاصيل في docs/DEPARTMENT_HEAD_ACTION_UX_REVIEW.md.
- إضافة اختبارَي التحويل والإنجاز على شاشة موبايل، للتحقق من إلزام اختيار القسم واسم الوجهة في التأكيد ومن عدم إرسال department_id مع finish.
- نجاح المجموعة الكاملة: 62 اختباراً. حفظ النتائج في docs/DEPARTMENT_HEAD_ACTION_UX_TESTS.jsonl؛ بقيت ملفات النافذة الواحدة مطابقة للمصدر.
- نجح بناء Web النهائي؛ التحليل دون أخطاء أو تحذيرات أو ملاحظات جديدة في كود رئيس القسم، مع بقاء ملاحظات النافذة الواحدة الثلاث القديمة.
- لم تتغير صلاحيات الخادم أو حمولة القرارات أو ملفات النافذة الواحدة أو الاعتماديات.

## 2026-12-28 — توضيح قرار المراجعة والتحويل

- نقل بطاقة إجراء رئيس القسم إلى أعلى شاشة المراجعة بعد اختيار الفرع وقبل إفادات الموظفين وقائمة الوثائق الطويلة.
- إبراز توضيح على زر الاعتماد: اختيار القسم التالي أو الإنجاز النهائي للمسار اليدوي، ومتابعة المسار تلقائياً للمسار التلقائي، ومتابعة مسار الفرع للتنفيذ المتوازي.
- إبقاء التحقق من available_actions وتحديث الصلاحيات قبل القرار كما هو؛ لم تتغير حمولة API أو ملفات النافذة الواحدة.
- نجاح اختبارات المراجعة الستة، ومنها اختباران جديدان لظهور الاعتماد بالموبايل قبل القوائم الطويلة وغيابه عند عدم وجود صلاحية من الخادم.

## 2026-12-28 — استكمال المواطنين والموظفين والسجلات والجلسة

- إضافة شاشتَي department_head_directory_screen.dart وdepartment_head_citizen_screen.dart ضمن screens/department_head_screens، وprovider للقوائم ضمن features/department_head، مع pagination ضمن screens/widgets.
- إضافة المواطنين وموظفي القسم للقائمة بنفس الغلاف والهوية، وفتح ملف المواطن من المعاملة ومن نتائج البحث، ثم فتح تفاصيل أي معاملة متاحة له.
- البحث عن المواطن POST يحافظ على الرقم الوطني خارج URL؛ دعم حد نتائج البحث وشكلي pagination المختلفين للمواطنين والموظفين ومعاملات المواطن.
- إضافة department_head_governance_history.dart لطلبات الإغلاق التاريخية والرفض المحفوظ والتنبيهات والتصعيدات. تصحيح قراءة نوع طلب الإغلاق من action كما في الخادم.
- توحيد معالجة 401 في خدمة رئيس القسم، وتنظيف بيانات providers، ومنع استجابة قديمة من تحديث جلسة جديدة أو إنهائها. الخروج المحلي ينفّذ حتى إذا فشلت الشبكة، ومسار main الخاص بالرئيس يزيل الشاشات الفرعية ويمنع الاستعادة الآلية فور الخروج.
- إضافة إدارة Push مستقلة بموصّل قابل للتهيئة: PUT/DELETE للجهاز، UUID ثابت، إذن المستخدم وتجديد الرمز وفتح transaction_id وفك الاشتراك وحذف FCM token قبل الخروج. هذه الطبقة مختبرة بموصّل وهمي؛ Firebase الفعلي غير مفعّل لغياب الحزم وإعدادات المشروع. أُرسل أمر تثبيت الحزم للمستخدم ولم يثبّتها الوكيل.
- توثيق Firebase والقالب غير النشط في docs/FIREBASE_PUSH_SETUP_AR.md وdocs/FIREBASE_DEPARTMENT_HEAD_ADAPTER.dart.txt؛ لا imports غير قابلة للحل في lib ولا main إضافي.
- الاختبارات الكاملة: 58 اختباراً ناجحاً، تشمل 15 اختباراً جديداً للقوائم والخصوصية والجلسات والتنقل وPush. سجل JSON في docs/DEPARTMENT_HEAD_COMPLETION_TESTS.jsonl. المعاينات ببيانات وهمية: department-head-citizens-desktop.png وdepartment-head-employees-mobile.png.
- نجح بناء Web النهائي من main.dart بعد هذه التعديلات، والتحليل الكامل دون أخطاء أو تحذيرات؛ تبقت فقط ملاحظات النافذة الواحدة الثلاث القديمة. بعد ضبط اتجاه الأرقام وتحميل الأصول في المعاينات، نجحت اختبارات الواجهة الخمسة المتأثرة أيضاً.
- جرد Dart الجديد صار 39 ملفاً. ملفات النافذة الواحدة وApiClient والثيم الأصلي مطابقة للأصل، ومراجع Diab العشرة دون تغيير؛ الاختلافان الأصليان في local هما main.dart ونموذج اعتماد رئيس القسم الموثقان سابقاً. لم يتغير الخادم أو original أو الاعتماديات.

## 2026-12-28 — تنظيف ملاحظات المحلل الظاهرة في VS Code

- إزالة 40 ملاحظة من 15 ملفاً تخص رئيس القسم واختباراته: إضافة أقواس كتل if، إزالة imports غير اللازمة، واستخدام initializing formals وتنسيق الملفات المعدلة فقط.
- إبقاء الملاحظات الثلاث الأصلية الخاصة بالنافذة الواحدة دون تعديل: value المهجورة في موضعين من create_transaction_screen.dart، وuse_null_aware_elements في citizen_summary_card.dart.
- حفظ بصمات ما قبل التنظيف وقائمة الملفات المعدلة في docs/LINT_CLEANUP_BEFORE_HASHES.json وdocs/LINT_CLEANUP_CHANGED_FILES.json، وتحديث جرد الملفات.
- نجاح الاختبارات الـ43، والتحليل الكامل دون أخطاء أو تحذيرات؛ تبقت الملاحظات الأصلية الثلاث فقط.
- نجاح بناء Web بعد التنظيف من main.dart بواسطة flutter build web --no-pub --no-wasm-dry-run.
- مقارنة ملفات lib بالأصل: الاختلافان في النسخة المحلية هما main.dart الموثق سابقاً ونموذج رئيس القسم approve_stage_request_model.dart الذي نُظف أسلوبه. ملفات النافذة الواحدة وApiClient والثيم الأصلي لم تتغير، والمصدر في original محفوظ.

## 2026-12-28 — مراجعة الأمان والأداء

- إضافة 7 اختبارات أمنية في local/test/department_head_security_audit_test.dart؛ نجاح المجموعة الكاملة 43/43 بزمن 11.43 ثانية.
- نجاح بناء Web تزايدي خلال 30.60 ثانية، والتحليل المحدد للميزة دون أخطاء أو تحذيرات، مع 23 ملاحظة info.
- قياس شاشة الدخول بمتصفح معزول: FCP أول زيارة 6.90 ثانية، ووسيط 3 إعادات تحميل مع الكاش 452 ms. لا يشمل القياس شاشات مصادقاً عليها أو سرعة API.
- مطابقة 61 حزمة hosted مع OSV دون نتائج مطابقة؛ حفظ الاستجابة الخام وحدود الفحص.
- توثيق ملاحظات تخزين التوكن والخروج المحلي وانتهاء الجلسة وذاكرة المرفقات، مع تحليل بطء CDN وحجم الموارد وطلبات القائمة، في docs/SECURITY_PERFORMANCE_REPORT_AR.md.
- إضافة خط أساس .ecc/benchmarks/department_head_2026-12-28.json وسكربت قياس Python دون اعتماديات إضافية.
- لم تتغير ملفات التطبيق lib أو الاعتماديات أو النافذة الواحدة؛ هذه مراجعة وتقرير واختبارات، دون إصلاحات تطبيقية أو طلبات على API الإنتاج.

## 2026-12-28 — تدقيق إجراءات الفروع والفلاتر

- إصلاح ربط طلبات الإغلاق بصلاحيات الفرع وtoken_id الصحيح بدلاً من صلاحيات المعاملة الأم.
- ضبط موافقة ورفض وسحب موافقة استثناء النواقص بحسب المرحلة والتكليف والمستخدم وحالة الاستهلاك.
- إضافة department_head_deadline_card.dart ضمن screens/widgets لعرض مهلة كل فرع وتوضيح التأخير عند توفر الصلاحية.
- ربط مجموعات التفاصيل الفعلية لعرض أسماء الموظفين والوثائق الناقصة ومراجعات الفرع المحدد، وتطبيع أعلام الوثائق الرقمية.
- أسباب الرفض تعرض label وتقبل is_active الرقمي.
- إصلاح انتظار المواطن ليشمل الفروع المتوازية المنتظرة، ومنع تعارض فلتر المراجعة والمرحلة معه؛ إزالة تكرار حالة نوع المراجعة بين الفلاتر والتبويبات.
- تحديث جرد ملفات Dart الجديدة إلى 32 ملفاً، وتوثيق الإجراءات والحالة والتحقق في docs/DEPARTMENT_HEAD_CLICK_PATH_AUDIT.md.
- نجاح 35 اختباراً في المجموعة الكاملة ثم اختبارات التنقل الأربعة بعد إضافة اختبار الانتظار: 36 اختباراً بالمجموع. نجح بناء Web، والتحليل دون أخطاء أو تحذيرات مع ملاحظات أسلوبية.
- ملفات النافذة الواحدة وApiClient والثيم الأصلي مطابقة للأصل. main.dart هو الملف الأصلي الوحيد المختلف كما وُثق سابقاً؛ لم يُضف main جديد أو اعتماديات. مراجع Diab العشرة دون تغيير. لم تُرسل إجراءات على خادم التشغيل.

## 2026-12-28 — تأسيس النسخة المحلية

- المصدر: original/msar1-main/source-code، محفوظ دون تعديل.
- نسخ ملفات lib فقط إلى local، وتعديل imports من msar1 إلى massar_department_head.
- إبقاء ملفات المنصات وSDK وإعدادات البناء من مشروع Flutter الجديد.
- لم تُنسخ pubspec.yaml أو pubspec.lock أو المكتبات المحملة أو مخلفات البناء من المصدر.
- إضافة http وshared_preferences وpath بواسطة Flutter المحلي لتلبية imports الموجودة.
- إضافة assets من حزمة MASSAR_BRAND_HANDOFF مع رخص الخطوط.
- استبدال lib/core/theme/app_theme.dart بثيم الهوية وإضافة aliases للأسماء القديمة لضمان توافق الكود المنقول.
- إضافة lib/core/theme/geometric_background.dart من حزمة الهوية.
- تعديل local/pubspec.yaml لتعريف الأصول والخطوط والملف التجريبي reception_home.json.
- استبدال اختبار العداد المولّد باختبار إعدادات الهوية.

## المتبقي

- تنفيذ شاشات رئيس القسم السبع وفق ملفات original/department-head.
- تطبيق الصور والشعار والزخرفة داخل الشاشات؛ الثيم والخطوط مسجلان حالياً.
- تحويل التوجيه من الاستقبال إلى رئيس القسم عند تنفيذ شاشاته.
- ربط API رئيس القسم بعد استلام توثيقه؛ الكود المنقول يحتفظ بربط الاستقبال الأصلي.

## ملفات الكود المنسوخة من الأصل
- lib/main.dart
- lib/core/models/department_head/approve_stage_request_model.dart
- lib/core/models/department_head/assign_transaction_request_model.dart
- lib/core/models/department_head/closure_decision_request_model.dart
- lib/core/models/department_head/head_reason_request_model.dart
- lib/core/models/department_head/receive_stage_request_model.dart
- lib/core/models/reception/api_date_parser.dart
- lib/core/models/reception/citizen_input_model.dart
- lib/core/models/reception/citizen_model.dart
- lib/core/models/reception/create_transaction_model.dart
- lib/core/models/reception/reception_home_data.dart
- lib/core/models/reception/transaction_model.dart
- lib/core/models/reception/transaction_row_model.dart
- lib/core/models/reception/transaction_type_model.dart
- lib/core/models/transaction_details/assignment_model.dart
- lib/core/models/transaction_details/closure_model.dart
- lib/core/models/transaction_details/closure_request_model.dart
- lib/core/models/transaction_details/department_model.dart
- lib/core/models/transaction_details/event_model.dart
- lib/core/models/transaction_details/event_page_model.dart
- lib/core/models/transaction_details/pagination_model.dart
- lib/core/models/transaction_details/review_model.dart
- lib/core/models/transaction_details/stage_model.dart
- lib/core/models/transaction_details/transaction_detail_model.dart
- lib/core/models/transaction_details/user_model.dart
- lib/core/models/transaction_details/wait_period_model.dart
- lib/core/network/api_client.dart
- lib/core/network/api_constants.dart
- lib/core/network/request_key.dart
- lib/core/network/session_storage.dart
- lib/core/theme/app_theme.dart
- lib/features/department_service.dart
- lib/features/auth/login_provider.dart
- lib/features/auth/login_service.dart
- lib/features/auth/logout_provider.dart
- lib/features/auth/logout_service.dart
- lib/features/auth/profile_provider.dart
- lib/features/auth/profile_service.dart
- lib/features/reception/transaction_read_service.dart
- lib/features/reception/citizen_search/citizen_search_provider.dart
- lib/features/reception/citizen_search/citizen_search_service.dart
- lib/features/reception/completed_transactions/completed_transactions_provider.dart
- lib/features/reception/completed_transactions/completed_transactions_service.dart
- lib/features/reception/create_transaction/create_transaction_provider.dart
- lib/features/reception/create_transaction/create_transaction_service.dart
- lib/features/reception/home/reception_home_provider.dart
- lib/features/reception/home/reception_home_service.dart
- lib/features/reception/waiting_transactions/waiting_transactions_provider.dart
- lib/features/reception/waiting_transactions/waiting_transactions_service.dart
- lib/mock/reception_home.json
- lib/screens/auth_screens/login_screen.dart
- lib/screens/auth_screens/profile_screen.dart
- lib/screens/reception_screens/citizen_search_screen.dart
- lib/screens/reception_screens/completed_transactions_screen.dart
- lib/screens/reception_screens/create_transaction_screen.dart
- lib/screens/reception_screens/reception_home_screen.dart
- lib/screens/reception_screens/waiting_transactions_screen.dart
- lib/screens/widgets/app_form_widgets.dart
- lib/screens/widgets/app_info_banner.dart
- lib/screens/widgets/app_search_bar.dart
- lib/screens/widgets/app_shell_responsive.dart
- lib/screens/widgets/citizen_summary_card.dart
- lib/screens/widgets/logout_dialog.dart
- lib/screens/widgets/national_id_search.dart
- lib/screens/widgets/quick_action_card.dart
- lib/screens/widgets/reception_navigation.dart
- lib/screens/widgets/responsive_results_table.dart
- lib/screens/widgets/results_pagination.dart

## تحديث حدود العمل: عدم تعديل النافذة الواحدة

- استعادة جميع ملفات Dart المنسوخة من الأصل حرفياً، بما فيها ثيم الاستقبال وملف الدخول.
- إبقاء اسم حزمة Dart msar1 لضمان عدم تغيير imports الخاصة بالنافذة الواحدة؛ اسم مجلد المشروع يبقى local.
- عزل الهوية الجديدة في lib/core/theme/department_head_theme.dart بأسماء DepartmentHeadTheme وDepartmentHeadColors.
- لا تعديلات على شاشات أو خدمات أو منطق النافذة الواحدة.
- استلام توثيق API وحفظ نسخة مرجعية في docs/DEPARTMENT_HEAD_API_AR.md.
- ملاحظات النسخ وتغيير imports واستبدال الثيم أعلاه توثق خطوة سابقة تم التراجع عنها بهذا التحديث.

## تنفيذ أولي مستقل لرئيس القسم

### الملفات المضافة
- local/lib/main_department_head.dart: نقطة تشغيل مستقلة دون تعديل main.dart الخاص بالاستقبال.
- local/lib/department_head/head_api.dart: اتصال API مع Bearer والتحقق من الدور والقسم وقراءة أخطاء الحقول.
- local/lib/department_head/head_app.dart: تسجيل الدخول، الإحصاءات، البحث والترقيم والفلاتر، انتظار المواطن، الحساب، التفاصيل وأزرار القرارات المتاحة وفروع التنفيذ المتوازي.

### التحقق
- dart format مكتمل.
- dart analyze للمدخل الجديد ومجلد department_head: لا أخطاء أو تحذيرات، أربع ملاحظات تنسيق.
- build web --no-pub متوقف لأن package_graph المحلي ما زال باسم الحزمة السابق؛ يحتاج flutter pub get ينفذه المستخدم حسب طلبه.
- لم يُختبر الاتصال بخادم التشغيل أو إرسال قرارات فعلية، ولا توجد بيانات دخول مقدمة.

### حدود النسخة الحالية
- التنفيذ أولي وليس مطابقة مكتملة للتصاميم السبعة؛ عرض السجلات التفصيلية يحتاج تسميات عربية وتصميماً أدق.
- لم تنفذ بعد المرفقات والتواصل والإشعارات وFirebase ومراجعة طلبات الإغلاق والاستثناءات وتوضيحات التأخير وترقيم سجل الأحداث.
- لا يوجد حفظ جلسة دائم؛ الجلسة الحالية في ذاكرة مدخل رئيس القسم فقط.
- إعادة محاولة قرار بعد خطأ شبكة تحتاج الاحتفاظ بالمفتاح والحمولة قبل إتاحة استخدامها في التشغيل؛ لا تعتمد النسخة الحالية لاتخاذ قرارات إنتاجية.
- لم تُعدّل ملفات النافذة الواحدة أو المصدر الأصلي.

### أوامر المستخدم
من local:
flutter pub get
flutter run -d chrome -t lib/main_department_head.dart

## إعادة تنظيم رئيس القسم بنفس بنية المشروع

- إزالة المجلد المضاف lib/department_head بعد نقل ملفاته.
- الشاشات: lib/screens/department_head_screens/department_head_home_screen.dart وdepartment_head_transaction_details_screen.dart.
- العناصر المشتركة: lib/screens/widgets/department_head_card.dart.
- الخدمة: lib/features/department_head/department_head_service.dart.
- إدارة تحميل القوائم والإحصاءات: lib/features/department_head/department_head_provider.dart وفق ChangeNotifier الموجود بالمشروع، مع حماية من الاستجابات القديمة والتخلص من provider.
- تحديث imports للمدخل والاختبارات بعد النقل.
- نجاح اختبار الهوية واختبار احتفاظ إعادة الطلب بنفس مفتاح العملية والحمولة.
- تحليل ملفات الميزة: لا أخطاء أو تحذيرات؛ أربع ملاحظات أسلوبية.
- ما زالت مطابقة التصاميم وتنفيذ الوظائف المتبقية المذكورة سابقاً قيد العمل؛ هذا التحديث يخص التنظيم.

## دمج التشغيل ضمن main.dart الأصلي

- حذف local/lib/main_department_head.dart نهائياً؛ التشغيل الآن flutter run المعتاد.
- تعديل local/lib/main.dart فقط لإضافة مسار department_head بعد التحقق من الحساب والدور والقسم، بما يشمل استعادة الجلسة وتسجيل الخروج.
- الإبقاء على فرع receptionist وشاشاته وخدماته وثيمه.
- إزالة شاشة الدخول المكررة من DepartmentHeadHomeScreen؛ تستقبل بيانات الحساب والخدمة وonLogout من main.dart، بنفس نمط تمرير الاعتماديات الموجود.
- إزالة دالة تسجيل الدخول المكررة من DepartmentHeadService؛ الدخول عبر LoginProvider وLoginService الأصليين.
- تخصيص Theme رئيس القسم حول فرعه فقط.
- أوامر التشغيل القديمة التي تتضمن main_department_head.dart أعلاه ملغاة.

## تحسين التصميم وربط الوظائف — 2026-12-28

### التصميم
- إعادة بناء لوحة رئيس القسم وفق ترتيب الشاشات المرجعية مع هوية مسار الخضراء والذهبية وخط NotoSansArabic.
- بطاقات إحصاءات متجاوبة، شريط جانبي، شريط حساب وإشعارات، جدول معاملات وبطاقات للموبايل، شارات حالات عربية، وحالات تحميل وفراغ وخطأ.
- إضافة فلاتر النوع وصاحب العهدة ونوع المراجعة والتاريخ والتأخير؛ التحقق من ترتيب تاريخي البداية والنهاية.
- شاشة حساب شخصية وشاشتا قرار ومراجعة نتيجة موظف مستقلتان ضمن screens.
- حقول نموذج القرار والتحقق منها وتأكيد الإرسال قبل القرارات.

### الربط
- ربط مركز الإشعارات وعَدّ غير المقروء والقراءة الفردية والكلية وفتح المعاملة من الإشعار.
- تفاصيل المعاملة: الإصدار، العهدة، المسار، الفروع، الطابور، مهل المعالجة، سجلات التكليف والانتظار والتأخير والحركة مع ترقيم الأحداث.
- قرارات الاستلام والتكليف والتصحيح والانتظار والاعتماد والرفض والإلغاء من available_actions.
- مسارات مراجعة طلبات إغلاق الموظف، ومراجعة استثناء النواقص وتوضيح التأخير.
- تسجيل التواصل وعرض سجله، وقائمة المرفقات والتنزيل المصادق ومعاينة الصور.
- خدمة الرفع multipart جاهزة ومختبرة؛ واجهة اختيار الملف والحفظ تنتظر إضافة المكتبة بواسطة المستخدم، ولم تُربط بعد بزر رفع.
- استخدام ApiClient الأصلي للـJSON والـmultipart والتنزيل، دون تعديل ملفه.
- PendingCommand model وDetailsProvider لحفظ المفتاح والحمولة عند النتيجة غير المؤكدة، وقفل القرارات الجديدة، وإعادة المحاولة بنفس البيانات. عند 409 تُحمّل التفاصيل دون إعادة القرار تلقائياً.
- المدخل الوحيد main.dart. لم يُنشأ main آخر.

### التحقق والحدود
- بناء الويب من main.dart نجح.
- سبعة اختبارات نجحت (حالات الواجهة والحفظ وإعادة المحاولة والهوية)، ثم نجح اختبارا رفع multipart ومنع الامتداد غير المسموح.
- اختبار واجهة الكمبيوتر 1600×1200 والموبايل 390×844 دون تجاوزات، ومعاينات ضمن local/ui_previews ببيانات تجريبية فقط.
- لم تُجرَ طلبات على حساب حقيقي أو قرارات على بيانات التشغيل؛ نجاح الاختبارات لا يثبت نشر الـAPI على الخادم.
- Firebase Push غير مفعّل؛ يحتاج ملفات وإعدادات Firebase الخاصة بالتطبيق والخادم.
- اختيار الملفات وحفظها بانتظار تنفيذ المستخدم لأمر إضافة مكتبة الملفات. لا تثبيت مكتبات من طرف الوكيل.


## إكمال اختيار المرفقات ورفعها وحفظها — 2026-12-28

- العثور على file_picker 13.6.3 في pubspec والـcache بعد أن أضافه المستخدم. لم يُنفّذ الوكيل أي pub add أو pub get.
- إضافة attachment_file_model.dart ضمن core/models/department_head، وخدمة department_head_file_service.dart ضمن features/department_head.
- التوافق مع pickFile وPlatformFile.readAsByteStream وsaveFile الخاصة بالإصدار المثبّت.
- قراءة محدودة حتى 10 MiB، والتحقق من الامتداد والملف الفارغ، مع تنظيف أسماء التنزيل من المسارات والمحارف غير الصالحة.
- إضافة department_head_attachment_form.dart وdepartment_head_image_preview.dart ضمن screens/widgets.
- ربط إضافة المرفق بالتصنيف والملاحظات والفرع، والتحقق من البيانات ثم إرسال multipart عبر ApiClient الأصلي.
- إظهار نتائج الرفع والحفظ، ومعالجة إلغاء نافذة الملفات والحفظ، وقفل التعديل والإغلاق عند بقاء عملية رفع غير مؤكدة حتى إعادة محاولتها بالمفتاح والملف نفسيهما.
- ربط تنزيل جميع المرفقات وحفظها، مع معاينة الصور والتكبير والحفظ من المعاينة.
- معالجة اختلاف file_picker_web: وضع التنزيل الافتراضي يبدأ تنزيل المتصفح ويعيد null، بخلاف إلغاء الحفظ في الأنظمة الأصلية.
- تثبيت RTL لنوافذ المرفقات والتواصل وتأكيد القرارات والخروج واختيار التاريخ؛ كانت نوافذ Navigator قد ترث LTR من جذر التطبيق.
- ضبط ألوان وخلفيات النوافذ الجديدة وفق هوية رئيس القسم فقط.
- تحديث شاشة الموارد لعرض خطأ تحديث تفاصيل المعاملة ومنع إرسال إجراء جديد قبل تحديث الإصدار.
- نجاح مجموعة الاختبارات الكاملة: 19 اختباراً، تشمل اختيار/إلغاء الملفات والحد الحجمي للقراءة، وحالات الرفع والتنزيل، وواجهة الموبايل وRTL والعمليات المعلقة.
- معاينة جديدة ببيانات وهمية: local/ui_previews/department-head-attachment-mobile.png.
- لم تُجرَ عمليات رفع أو تنزيل على خادم التشغيل؛ اختيار الملفات وحفظها اختُبرا ببدائل لمنصة الملفات، والنوافذ الأصلية على الأجهزة تحتاج تجربة فعلية.
- ملاحظة: انتظار مكتبة الملفات المذكور في الأقسام السابقة تم تجاوزه بهذا التحديث. يبقى تفعيل Firebase Push وتجربة حساب حقيقي كما هو موثّق في README.

- التحقق النهائي بعد تفعيل واجهة المرفقات: نجح بناء Web من main.dart، ونجحت الاختبارات الـ19. التحليل لم يجد أخطاء أو تحذيرات؛ تبقّت ملاحظات أسلوبية فقط.

## مطابقة تصميم مشروع forntend diab — 2026-12-28

- اعتماد local من مشروع diab كمصدر فعلي للغلاف والفلاتر والثيم وبطاقات الصفحة والحساب، وحفظ خريطة المصادر في docs/DIAB_DESIGN_MATCH.md.
- إضافة widgets: department_head_shell.dart وdepartment_head_page.dart وdepartment_head_search_filter_panel.dart وdepartment_head_summary_card.dart وdepartment_head_tracking_number.dart.
- تعديل شاشات رئيس القسم السبع والعناصر المشتركة الخاصة به لاستخدام نفس الغلاف والقائمة الداكنة والشريط العلوي والخطوط والهوامش والحقول والجداول ولوحة البحث.
- الشاشات المدفوعة بـNavigator تحمل سياق الغلاف معها، مع الحفاظ على الخدمات والـproviders والـAPI والمدخل الواحد.
- نسخ المظهر فقط من ملفات الدور الآخر، وتكييف تسميات رئيس القسم وصلاحياته وإشعاراته. لم تُنسخ اعتماديات أو إصدارات أو ملفات منصات أو منطق المصادقة الخاص بـdiab.
- فحص بصري مباشر مقابل AppShell المرجعي: صفر اختلافات في منطقة الشعار والقائمة والألوان والتحديد للشريط الجانبي (336000 بكسل، خارج التذييل المعدل نصه).
- نجاح الاختبارات الـ22، مع ثلاثة اختبارات جديدة للتنقل داخل الغلاف ولوحة البحث وقائمة الموبايل؛ وبعد تعديل مظهر الأزرار نجحت اختبارات الواجهة التسعة المتأثرة.
- التحقق ببصمات الملفات: ملفات diab المرجعية التسعة بقيت دون تغيير. ملفات lib الأصلية في نسختنا بقيت مطابقة للمصدر باستثناء main.dart الذي سبق توثيق إضافة توجيه رئيس القسم فيه.
- لم تتغير النافذة الواحدة أو تسجيل الدخول المشترك، ولم يُضف main جديد، ولم ينفّذ الوكيل أي تثبيت مكتبات.

- البناء النهائي بعد مطابقة الإعدادات الافتراضية للأزرار: نجح flutter build web --no-pub --no-wasm-dry-run من main.dart.

## تطبيق التصميم على التفاصيل والقرار والمراجعة والمرفقات — 2026-12-28

- إضافة widgets ضمن screens/widgets: department_head_section_header.dart وdepartment_head_stage_progress.dart وdepartment_head_timeline_item.dart.
- إضافة core/models/department_head/review_choice_model.dart لنقل اختيار الإجراء والفرع بين شاشة المراجعة والتفاصيل.
- تطبيق بطاقة العنوان المرجعية على شاشات التفاصيل والقرار والمراجعة والإشعارات والمرفقات والتواصل، ونمط سجل الحركة من شاشة تفاصيل الموظف المرجعية.
- استبدال شرائح المسار الثابتة بحالة مبنية على current_stage_status؛ مع تجنّب جمع حالات الفروع المتوازية في إنجاز واحد مفترض.
- ربط إجراءات شاشة المراجعة مباشرة بنموذج القرار، وإعادة تحميل التفاصيل والتحقق من available_actions قبل فتح القرار. الإجراء الذي فقد صلاحيته لا يُرسل.
- دعم اختيار الفرع من شاشة المراجعة، وإرسال token_id الخاص به؛ لا تُرسل حقول التحويل اليدوي في الاعتماد المتوازي أو التلقائي.
- إضافة ربط وثيقة اختيارية عند الرفض، من requirements الحالية فقط، وإرسال rejection_requirement_id مع سبب الرفض الفعال.
- تعديل عرض الزمن السالب إلى صفر بدلاً من عرضه كزمن متبقٍ موجب.
- نجاح الاختبارات المحلية الـ27، بما فيها خمسة اختبارات جديدة لسير الاعتماد والمراجعة والرفض. لم تُرسل قرارات فعلية على خادم التشغيل.
- مراجعة بصمات ملفات المصدر: ملفات diab المرجعية العشرة لم تتغير، وملفات النافذة الواحدة والثيم الأصلي وApiClient مطابقة للأصل. لم يُضف main أو مكتبات جديدة.

- البناء النهائي بعد هذه التعديلات نجح من main.dart بواسطة flutter build web --no-pub --no-wasm-dry-run؛ لا أخطاء أو تحذيرات تحليل في الملفات المتأثرة، وتبقت ملاحظات أسلوبية فقط.
