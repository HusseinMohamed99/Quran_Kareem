# قرآن كريم — Quran Kareem

تطبيق Flutter لتلاوة القرآن الكريم ودراسته والاستماع إليه: سور وآيات، مقرئين، راديو، تفسير صوتي، روايات، وفيديوهات — بهوية **Mushaf Night** (ليل زمردي + دهبي).

> **English summary:** A Flutter Quran app for recitation, study, and listening — Surahs & Ayahs, reciters, live radio, audio Tafsir, Riwayat, and videos — with a "Mushaf Night" emerald-night + gold identity. Firebase is already configured in this repo. The code was **not compiled or tested in this environment** (no Flutter SDK here); the first build runs on the maintainer's machine.

## المميزات

- **المصحف:** قايمة السور مع البحث **باسم السورة أو رقمها** (الأرقام العربية المشرقية ١٢٣ شغالة)، وقراية الآيات بتلاوة الشيخ مشاري العفاسي.
- **بحث جوه السورة:** ابحث في آيات السورة بالنص، أو اكتب **رقم آية** عشان توصلها على طول.
- **مشاركة آية:** شارك أي آية بنص منسّق: ﴿النص﴾ — سورة كذا، الآية رقم كذا — من تطبيق قرآن كريم.
- **المقرئين:** قايمة مقرئين من mp3quran.net، مع **مفضلة** (نجمة دهبي) وفلتر "المفضلة فقط".
- **راديو:** إذاعات قرآن لايف.
- **تفسير:** تفسير صوتي مع تنقّل بين السور.
- **روايات وفيديوهات:** عرض روايات مختلفة لنص القرآن، وقايمة فيديوهات.
- **تحديثات:** فحص تحديث عند البداية عن طريق Firebase Remote Config.

## التقنية

- Flutter + Dart (SDK `^3.8.0`)، BLoC/Cubit، Dio، `audioplayers` + `audio_service`.
- مصادر البيانات: `mp3quran.net/api/v3` (سور، راديو، روايات، تفسير، فيديوهات، مقرئين) و `api.alquran.cloud` (نص القرآن — تلاوة ar.alafasy).
- Firebase: Core + Analytics + Crashlytics + Remote Config — **موجودة أصلًا في الريبو** (`firebase_options.dart`)، ومفيش مشروع Firebase جديد مطلوب.
- **مفيش أي package جديد** اتضاف في نسخة 2.0.0.

## التشغيل

```bash
flutter pub get
flutter run
```

والتستات:

```bash
flutter test
```

## ملاحظات صريحة — اقراها قبل أول build

- **الكود لم يُكومبايل أو يُختبر هنا** — مفيش Flutter SDK في بيئة التطوير دي. أول `flutter pub get` + `flutter run` + `flutter test` عند حسين، ولو الـ build ضرب يبعت نص الـ error زي ما هو.
- **المفضلة in-memory حاليًا:** مفضلة المقرئين بتتحفظ في الذاكرة بس وبتضيع مع إغلاق التطبيق. الحفظ الدائم محتاج `shared_preferences`، وده package جديد — هيتضاف بس بموافقة حسين.
- **تغيير الـ package id لسه متأجل:** اسم الباكدج الداخلي `moshaf_app` والـ `applicationId` هو `com.Dev.quranKareem` والـ namespace لسه `com.example.moshaf_app`. تغييرهم محتاج تسجيل تطبيقات Firebase جديدة، فمتسابين كخطوة مستقبلية.
- الروابط القديمة لريبو `Moshaf_App` و APK نسخة `v1.0.0` اتشالت من الـ README ده.

## الإصدار

**2.0.0+16** — تحويل كامل على 4 مراحل: أساس (https + Dio موحّد + حراسة null + dispose للمشغلات)، هوية Mushaf Night، فيتشرز البحث والمفضلة والمشاركة، وتنضيف وتوثيق.
