# Dartotsu TV Edition

نسخة **Android TV** من Dartotsu — نفس التطبيق والسورس الأصلي
([aayush2622/Dartotsu](https://github.com/aayush2622/Dartotsu) — Flutter)،
معدّلة خصيصاً للتلفاز والريموت والبوكسات الضعيفة.

> هذا الريبو **خاص (Private)** وهو مساحة عمل التطوير والتوزيع.
> Dartotsu الأصلي أداة تتبّع/إدارة قوائم، لا يستضيف محتوى؛
> المستودعات والإضافات من جهات ثالثة على مسؤولية مستخدمها.

## ما الذي تغيّر عن الأصلي؟ (مختصر)

| المجال | الأصلي | TV Edition |
|---|---|---|
| إضافة مستودع | رابط كامل فقط في v1.2.2؛ وفي `main` حلّ shortcode جزئي لـCloudStream فقط | **Short Code عام**: أي كود `cutt.ly`، أو `!code` عبر `py.md`، أو أرقام، في كل نوافذ الإضافة، مع fast-path أوفلاين لأكواد معروفة |
| روابط التثبيت | `cloudstreamrepo://` و`cs.repo` تُسقَط بصمت (لا intent-filter + شرط host خاطئ) | تصل للتطبيق، تُحلّ لأيكن `https`، وتُعرض للتأكيد قبل الإضافة |
| جهاز التلفاز | Leanback Launcher + بانر موجودان، بلا ضبط TV آخر | اسم "Dartotsu TV"، أفقي دائماً، `gamepad` اختياري، `leanback` اختياري عمداً للبوكسات غير المعتمدة |
| الوزن/الأداء | Universal 108MB + x86 + كاميرا + كاش صور 96MB | **ARM فقط** (v7a + arm64) ~41MB لكل APK، بلا إذن كاميرا، كاش صور 32MB على TV حقيقي |
| التحديثات | محدّث داخلي لبناءات الهاتف upstream | معطّل عمداً هنا (كان سيستبدل نسخة TV ببناء هاتف) — التحديث يدوي من Releases هذا الريبو |

التفاصيل في [RELEASE_NOTES.md](RELEASE_NOTES.md).

## 🔑 Short Code — كيفاش نستعملو

في **Extensions ← المستودعات ← Add Repository** اكتب أيّاً من:

- **كود مباشر:** `megarepo` ← MegaRepo، `3737` ← نفس الـMegaRepo،
  `cspr` / `0094` ← المستودع الرسمي لـCloudStream.
  هذه الأربعة مضمّنة وتشتغل فوراً **حتى بلا إنترنت**.
- **أي كود آخر:** اكتب الكود كما هو (أحرف/أرقام/`_`/`-`) وسيُحلّ عبر
  `cutt.ly/<code>` — الأكواد حساسة لحالة الأحرف كما في CloudStream الأصلي.
- **كود يبدأ بـ `!`:** `!something` يُحلّ عبر `py.md`.
- **رابط ملصق:** `https://cutt.ly/megarepo` أو `https://py.md/xyz` يعملان أيضاً.
- **روابط تثبيت:** `cloudstreamrepo://raw.githubusercontent.com/.../repo.json`
  و`https://cs.repo/raw.githubusercontent.com/...` — نفس الرابط يُلصق
  في نفس الخانة، أو يُفتح من المتصفح على التلفاز فيقترح التطبيق تلقائياً.
- **أو الرابط الكامل** كما كان — ما زال يعمل، بلا أي تغيير.

نفس الدعم موجود في نافذة إضافة مستودع **الإضافات (Plugins)**.
الحقل يُركّز تلقائياً، وEnter في لوحة مفاتيح التلفاز يؤكد مباشرة.
التحقق من التكرار يتم على الرابط **المحلول**، فلا يُضاف نفس المستودع مرتين.

> ⚠️ كود صحيح الشكل لكن غير موجود عند cutt.ly/py.md يعطي رسالة
> "shortcode not found" — هذا يعني أن صاحب المستودع لم ينشئ رابطاً
> مختصراً أصلاً، وليس عطلاً في التطبيق. وقتها الصق الرابط الكامل مرة واحدة.

## 📺 التثبيت على Android TV

1. من Releases نزّل الـAPK المناسب لبوكسك:
   `arm64-v8a` لمعظم الأجهزة الحديثة، `armeabi-v7a` للأجهزة القديمة 32-bit.
2. انقله للبوكس (USB / Send-in-TV / تحميل مباشر من التلفاز) وثبّته —
   السماح بـ"التثبيت من هذا المصدر" مطلوب مرة واحدة per مصدر.
3. يظهر **Dartotsu TV** في لانشر التلفاز (أيقونة عريضة TV banner).
   التنقّل كله بالـD-pad: أسهم + OK + Back، مع إبراز focus واضح.
4. سجّل دخول AniList/MAL... من نفس شاشات الأصلي، ثم أضف المستودعات
   بالـShort Code كما فوق.

نفس `applicationId` الأصلي (`ani.aayush262.dartotsu`) — أي بيانات دخول/
قوائم موجودة من نسخة سابقة على نفس الجهاز تبقى كما هي.

## 🛠️ البناء من السورس

البناء يتم في GitHub Actions (`.github/workflows/build-tv.yml`) لأن
بوكسات/بيئات التطوير الصغيرة لا تتحمّل بناء Flutter + Rust plugins:

```bash
flutter pub get
flutter test test/cs_repo_url_test.dart
flutter build apk --release --split-per-abi \
  --target-platform android-arm,android-arm64
```

- يتطلب `.env` في جذر المشروع (أصل bundled asset): `hash=<git-sha>`.
- التوقيع للإصدار: أسرار الريبو `TV_KEYSTORE_BASE64` /
  `TV_KEYSTORE_PASSWORD` / `TV_KEY_ALIAS`. من دونها يبني الـworkflow
  APK موقّعاً بـdebug key (للتجربة فقط، لا يصلح كتحديث فوق بناء موقّع).
- الأكواد المعروفة وخريطة الحلّ في `lib/Screen/Extension/CsRepoUrl.dart`،
  وكشف TV الأصلي (UiMode) في `lib/Utils/TvMode.dart` + قناة
  `dartotsu/tv` في `MainActivity.kt`.

## ⚠️ ملاحظات مهمة

- **التحديثات يدوية** من Releases هنا. لا تعتمد على محدّث Dartotsu الداخلي
  في هذه النسخة — معطّل قصداً حتى لا يستبدل بناءَ TV ببناء هاتف upstream.
- **مفتاح توقيع TV** محفوظ كسرّ في GitHub Actions + نسخة احتياطية عند صاحب
  الريبو. هذا الريبو خاص؛ **إن أصبح عاماً يوماً ما، أبقِ المفتاح سراً**
  (لا تُضفه للسورس أبداً) وإلا أمكن لأي أحد توقيع تحديثات مزيفة بهوية التطبيق.
- الأكواد/المستودعات المضمّنة كـfast-path هي فقط الرسمي وMegaRepo loader
  الموثّقة علناً في ويكي CloudStream؛ أي كود آخر يكتبه المستخدم بنفسه
  يُحلّ عاماً. التطبيق لا يضيف أي مستودع افتراضياً.

---

English summary: Android TV edition of Dartotsu (Flutter) built from
upstream source. Adds generic CloudStream-style shortcode resolution
(cutt.ly / py.md, numeric codes, pasted shortener links,
`cloudstreamrepo://` and `cs.repo` install links — previously dropped),
ARM-only lightweight APKs, TV launcher/landscape/gamepad handling, a
smaller image cache on real TV devices, camera-permission removal, and
disables the upstream self-updater (which would overwrite this edition
with phone builds). Updates are manual via this repo's Releases.
