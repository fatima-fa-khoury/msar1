# GitHub Pages — مسار

- الرابط المعتمد: https://fatima-fa-khoury.github.io/msar1/
- المستودع الأصلي: `fatima-fa-khoury/msar1`، فرع `main`.
- مصدر Pages الحالي: جذر `main` (ملفات الويب المجمعة).
- كود Flutter القابل للتطوير والاختبار في المستودع الأصلي: `source-code/`.
- النسخة الخاصة من كود التطبيق: `deaa803/massar-frontend`.

## المزامنة

قبل كل رفع، نفّذ `git fetch` في المستودعين وقارن التغييرات البعيدة. لا تستبدل تحديثات أعضاء الفريق. أثناء تجهيز هذه النسخة، كان المستودع الأصلي على `cdb768741815bd2627cfa3a59647c16d1d84944d` ولم توجد commits جديدة بعد النسخة التي تمت مقارنتها، وكان المستودع الخاص على `4b262ea0a5da6520d23a4f2a2960eac2dbf4b41a` دون تحديثات بعيدة جديدة.

تُنقل الشيفرة والأصول والاختبارات وإعدادات Dart إلى `source-code/` مع إبقاء ملفات المنصات الأصلية وهوية تطبيقاتها. قيد Dart الحالي `^3.12.2` يتوافق مع الاعتماديات المثبتة وFlutter 3.44.6 المستخدم لبناء هذه النسخة. لا تُنقل `.git` أو `.dart_tool` أو مجلدات البناء داخل مصدر Flutter.

## البناء والنشر

من جذر كود Flutter:

```powershell
flutter test --no-pub
flutter build web --release --base-href /msar1/ --no-pub
```

انسخ محتويات `build/web/` إلى جذر مستودع `msar1` مع إبقاء `source-code/` وملفات إدارة المستودع. أضف `.nojekyll` إلى الجذر. افحص الملفات قبل commit ثم ارفع دون force. إعداد Pages الحالي ينشر هذا الفرع تلقائياً؛ تابع عملية `pages-build-deployment` حتى تنجح.

لا تحوّل المستودع إلى النشر من `source-code/web/`؛ هذا المجلد قالب Flutter وليس نسخة التطبيق المجمعة. يجب أن يحتوي `index.html` المنشور على `<base href="/msar1/">`.

يحتوي `deployment.json` في جذر الموقع المنشور على commit كود التطبيق وبصمة `main.dart.js` للتحقق من وصول الإصدار الصحيح، وليس مجرد نجاح طلب الصفحة الرئيسية.

## الاتصال بالخادم

API: `https://massaar.alwaysdata.net/api/v1`.

أصل المتصفح: `https://fatima-fa-khoury.github.io`. أعاد فحص OPTIONS لمسار `/auth/login` الحالة 204 مع السماح بهذا الأصل وطرق GET وPOST وPUT وPATCH وDELETE وOPTIONS ورؤوس accept وauthorization وcontent-type وidempotency-key وorigin وx-requested-with.

نجاح CORS وتوفر ملفات الموقع لا يثبتان عمل جلسة مصادق عليها؛ يحتاج اختبار مهام المستخدم الفعلية إلى حساب مخصص للاختبار.
