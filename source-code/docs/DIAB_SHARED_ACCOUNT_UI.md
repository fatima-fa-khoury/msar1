# واجهات الحساب المشتركة من Diab

## المصدر والنطاق

المصدر المحلي: `../forntend diab/local` نسبةً إلى جذر مساحة عمل fat.

- تسجيل الدخول: `lib/screens/auth/login_screen.dart`، مع الخلفية والشعار والزخرفة وحركة المقدمة.
- الحساب الشخصي: تصميم `lib/screens/department_employee/employee_profile_screen.dart`، مع تكييف المحتوى لدوري رئيس القسم والنافذة الواحدة.
- الأصول والخط والزخرفة موجودة مسبقاً في مشروع fat. تطابقت بصمتا الشعار وخلفية حمص بين المشروعين.

لم تُنقل تبعيات Provider أو مسارات مدير النظام والموظف؛ بقيت إدارة الجلسة والتوجيه بحسب الدور في `local/lib/main.dart` كما هي. لم يُعدّل مشروع Diab.

## الملفات والربط

- `local/lib/screens/auth_screens/login_screen.dart`: نفس تصميم Diab، ويستخدم `LoginProvider` الحالي و`onAuthenticated` الحالي. الحقول تُعطّل أثناء الطلب، وتبقى رسائل الخطأ والتحقق ومنع تكرار الدخول ومسح كلمة المرور بعد النجاح. تُحترم إعدادات تقليل الحركة.
- `local/lib/screens/auth_screens/account_profile_content.dart`: عرض مشترك للهوية الوظيفية والمهام والقيود، مع تعريف منفصل للمحتوى بحسب الدور. هذه النصوص توضيحية؛ الخادم يقرر الصلاحيات الفعلية.
- `local/lib/screens/auth_screens/account_profile_panel.dart`: تحديث وتحميل وإعادة محاولة مشتركة مع الإبقاء على البيانات السابقة عند فشل التحديث.
- ملف رئيس القسم يستخدم `DepartmentHeadService.request('/auth/me')`، لذلك يستفيد من التوكن ومعالجة 401 وحماية تغيّر الجلسة الموجودة.
- ملف النافذة الواحدة يستخدم `ProfileService` الحالي و`GET /auth/me` داخل الغلاف والتنقل الحاليين.
- `ProfileProvider`: يدعم التحميل من الخدمتين ويتجاهل اكتمال الطلب بعد التخلص منه.
- أُخفي زر «تحديث المعاملات» ضمن صفحة حساب رئيس القسم لصالح زر «تحديث بيانات الحساب».

لا توجد عمليات تعديل بيانات شخصية أو تغيير كلمة مرور أو إدارة حسابات الآخرين؛ شاشة إدارة حسابات مدير النظام في Diab خاصة بذلك الدور.

## التحقق

- نجحت اختبارات المشروع الـ117 بعد الدمج، بما فيها 5 اختبارات جديدة للتصميم والسلوك المشترك.
- نجح بناء نسخة الويب للإنتاج؛ تحليل ملفات الحساب المعدّلة والاختبارات الجديدة لم يُظهر أي ملاحظة.
- التحليل العام احتفظ بثلاث ملاحظات سابقة فقط: استخدام `value` في حقلين ضمن `create_transaction_screen.dart`، واقتراح null-aware في `citizen_summary_card.dart`.
- معاينات `local/ui_previews/shared-login-{desktop,mobile}.png` و`shared-profile-{desktop,mobile}.png` ببيانات وهمية؛ ليست إثبات اتصال بحساب حقيقي.

```powershell
cd local
flutter test --no-pub
flutter test --no-pub --dart-define=SAVE_UI_PREVIEW=true test/shared_account_ui_test.dart
flutter build web --release --no-pub
```

تُنشر هذه التغييرات ضمن مزامنة مستودع الكود الخاص وsource-code في المستودع الأصلي. رابط النسخة المعتمدة: https://fatima-fa-khoury.github.io/msar1/
