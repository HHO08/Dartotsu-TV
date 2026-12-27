# Dartotsu TV Edition — v1.2.3-tv1

نسخة Android TV من [Dartotsu](https://github.com/aayush2622/Dartotsu) مبنية من سورسه الرسمي مع تعديلات مخصّصة للتلفاز والريموت.

## ماذا تغيّر عن النسخة الأصلية؟

- **دعم Short Code كامل (مثل CloudStream):** اكتب الكود فقط بدل رابط كامل — مثل `megarepo` أو `3737` أو `cspr` أو `0094` — أو أي كود `cutt.ly`، أو بادئة `!` لروابط `py.md`، أو رابط ملصق `https://cutt.ly/...` / `https://py.md/...`. الأكواد المعروفة (`megarepo`/`3737`/`cspr`/`0094`) تتعرّف عليها النسخة فوراً حتى بلا إنترنت؛ أي كود آخر يُحلّ عبر إعادة توجيه الـshortener. يعمل في كل نوافذ "إضافة مستودع" (وليس CloudStream فقط) وفي نافذة إضافة مستودع الإضافات (plugins).
- **إصلاح روابط `cloudstreamrepo://` و `https://cs.repo/...`:** روابط التثبيت التي تنشرها المستودعات وويكي CloudStream كانت تُسقَط بصمت (لا intent-filter في الـManifest، وشرط `host == add-repo` في الـdeep-link handler). الآن تصل للتطبيق، تُحلّ، وتعرض تأكيداً قبل الإضافة.
- **Android TV أولاً:** اسم "Dartotsu TV" في لانشر التلفاز، بانر TV (320×180 موجود أصلاً)، اتجاه أفقي، ميزات `gamepad` اختيارية، وإبقاء `leanback` اختيارية عمداً حتى تُثبّت على بوكسات TV غير المعتمدة (Sideload).
- **مخففة لبوكسات TV الضعيفة:** بناء ARM فقط (`armeabi-v7a` + `arm64-v8a`) بلا Universal/x86، تخفيض ذاكرة صور التطبيق من 96MB إلى 32MB عند اكتشاف TV فعلياً (عبر UiMode)، وحذف إذن الكاميرا (لا كاميرا في التلفاز/USB scanner غير عملي بالريموت) حتى على مستوى الـmanifest merger.
- **حماية من التحديث المدمّر:** المحدّث الداخلي الأصلي يشير لبناءات الهاتف الأصلية — تثبيتها كان سيمسح كل تعديلات TV. في هذه النسخة التحديث التلقائي معطّل (يدوي من GitHub Releases)، مع رسالة واضحة عند طلب الفحص يدوياً.

التنقّل بالريموت (D-pad) وكل ميزات Dartotsu الأصلية باقية كما هي من السورس.

## أي ملف أثبّت؟

| جهازك | الملف |
|---|---|
| بوكس TV حديث (أغلب الأجهزة حالياً) | `DartotsuTV_Android_arm64-v8a_v1.2.3-tv1.apk` |
| بوكس TV قديم / 32-bit | `DartotsuTV_Android_armeabi-v7a_v1.2.3-tv1.apk` |

> ملفات `*-STOCK.apk*` إن وُجدت في هذا الإصدار هي APK الأصلي الرسمي v1.2.2 من upstream كما هو، للرجوع فقط — ليست نسخة TV.

## طريقة إضافة مستودع بالـShort Code على التلفاز

1. افتح **الإضافات/Extensions** ← **المستودعات Repositories** ← **إضافة مستودع**.
2. اكتب الكود فقط (مثلاً `megarepo`) — أو الصق الرابط الكامل، كلا الشكلين يعمل. حقل النص يُفتح تلقائياً بلوحة مفاتيح التلفاز، وزر Enter/OK في الريموت يؤكد مباشرة.
3. انتظر تحميل المستودع، ثم ثبّت الإضافات التي تريدها من قائمة "المتاح".

تنبيه: الإضافات والمستودعات من جهات ثالثة أنت مسؤول عنها؛ Dartotsu نفسه أداة تتبّع/إدارة ولا يستضيف محتوى.

---

Android TV build of Dartotsu from upstream source: full CloudStream-style shortcode support (bare codes, numeric codes, `cutt.ly` / `py.md` links, `cloudstreamrepo://` and `cs.repo` install links), ARM-only lightweight APKs, TV launcher/landscape/gamepad handling, lower memory footprint on real TV devices, and the upstream self-updater disabled so it cannot overwrite this edition with a phone build.
