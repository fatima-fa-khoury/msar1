# مسار — محافظة حمص

الموقع: https://fatima-fa-khoury.github.io/msar1/

توجد شيفرة Flutter في [`source-code/`](source-code/). يحتوي جذر المستودع على نسخة الويب المجمعة التي ينشرها GitHub Pages من فرع `main`.

لبناء الموقع من `source-code/`:

```powershell
flutter pub get
flutter test --no-pub
flutter build web --release --base-href /msar1/ --no-pub
```

بعد التحقق، حدّث ملفات الويب في جذر المستودع من محتويات `source-code/build/web/` مع إبقاء الشيفرة وملفات إدارة المستودع و`.nojekyll`. لا ترفع مفاتيح أو بيانات دخول أو مجلدات أدوات Flutter المؤقتة.

التفاصيل: [إرشادات المزامنة والنشر](source-code/docs/GITHUB_PAGES_DEPLOYMENT.md).

يمكن التحقق من نسخة الموقع عبر `deployment.json` الذي يحدد commit كود التطبيق وبصمة ملف JavaScript المنشور.
