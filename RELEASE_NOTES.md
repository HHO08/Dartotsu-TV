# Dartotsu TV Lite — v1.2.4-tv2

نسخة أخف بكثير من tv1، مركّزة على الإضافات فقط (Extensions-Only):

- **الشاشة الرئيسية = الإضافات دائمًا**: التطبيق يفتح مباشرة على شاشة Extensions (مع زر 🏠 صغير للرجوع للواجهة العادية عند الحاجة).
- **بدون حسابات نهائيًا**: حُذف قسم تسجيل الدخول بالكامل. لا AniList / MAL / Simkl / Trakt / Kitsu / MangaBaka / MangaUpdates / AnimePlanet / Comick — التطبيق يعمل بالإضافات فقط، وحتى التوكنات القديمة من أي تثبيت سابق تُمسح عند أول تشغيل لهذه النسخة.
- **بدون Discord RPC** نهائيًا، وبدون مزامنة/تنبيهات التتبع في الخلفية.
- **إصلاح لاغ المشغّل**: فك التشفير بالهاردوير (MediaCodec) مفروض دائمًا، وأُلغي الرجوع التلقائي لفك التشفير بالبرمجيات (السبب الرئيسي للّاغ على بوكسات TV الضعيفة، وكان يبقى أيّامًا بعد تفعيله مرة واحدة).
- **إصلاح الطرد التلقائي / الكراشات (نفاد الذاكرة)**: تقليص كاش المشغّل بقوة — cache من 300s إلى 60s، readahead من 30s إلى 10s، buffer من 64MB إلى 32MB، وذاكرة التورنت من 256MiB إلى 64MiB.
- **بدون أنيميشن** في الانتقال بين الشاشات الرئيسية (فتح أسرع واستجابة أخف للريموت).
- **APK أخف**: كل ملف الآن يحتوي مكتبات معماريته فقط (split-per-abi) بلا ~7MB زائدة.

دعم **Short Code** (CloudStream وغيره: اكتب الكود المختصر مثل `0094` أو `cspr` بدل الرابط الطويل) ما زال موجودًا كما في tv1.

## التثبيت
حمّل ملف معمارية جهازك (`arm64-v8a` لمعظم بوكسات TV الحديثة، `armeabi-v7a` للأجهزة الأقدم) وثبّته. يُثبَّت فوق tv1 مباشرةً مع الحفاظ على إضافاتك وإعداداتك.

---

# Dartotsu TV Lite — v1.2.4-tv2

A much lighter build than tv1, extensions-only:

- **Home screen is always Extensions** — the app opens straight onto the Extensions screen (small 🏠 button to reach the regular UI when needed).
- **No accounts at all** — the login section is gone. No AniList/MAL/Simkl/Trakt/Kitsu/MangaBaka/MangaUpdates/AnimePlanet/Comick: the app runs on extensions only. Any old tokens from a previous install are wiped on first launch of this build.
- **No Discord RPC**, no background tracker sync/alerts.
- **Player lag fixed** — hardware decoding (MediaCodec) is forced on, and the software-rendering auto-fallback (the main cause of lag on weak TV boxes, which used to stick for days once triggered) is disabled.
- **Auto-exit / OOM crashes fixed** — player caches slashed: cache 300s→60s, readahead 30s→10s, buffer 64MB→32MB, torrent demuxer 256MiB→64MiB.
- **No animations** on main screen transitions.
- **Lighter APKs** — true per-ABI splits, no spare-architecture libraries.

Short Code support (type `0094` or `cspr` instead of the long repo URL) from tv1 is still included.

Installs over tv1, keeping your extensions and settings.
