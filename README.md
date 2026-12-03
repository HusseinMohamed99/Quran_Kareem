# قرآن كريم — Quran Kareem

تطبيق Flutter لتلاوة القرآن الكريم ودراسته والاستماع إليه: سور وآيات، مقرئين، راديو، تفسير صوتي، روايات، وفيديوهات — بهوية **Mushaf Night** (ليل زمردي + دهبي).

> **English summary:** A Flutter Quran app for recitation, study, and listening — Surahs & Ayahs, reciters, live radio, audio Tafsir, Riwayat, and videos — with a "Mushaf Night" emerald-night + gold identity. Firebase is already configured in this repo. The code was **not compiled or tested in this environment** (no Flutter SDK here); the first build runs on the maintainer's machine.

## المميزات

- **المصحف:** قايمة السور مع البحث **باسم السورة أو رقمها** (الأرقام العربية المشرقية ١٢٣ شغالة)، وقراية الآيات بتلاوة الشيخ مشاري العفاسي.
- **بحث جوه السورة:** ابحث في آيات السورة بالنص، أو اكتب **رقم آية** عشان توصلها على طول.
- **مشاركة آية:** شارك أي آية بنص منسّق: ﴿النص﴾ — سورة كذا، الآية رقم كذا — من تطبيق قرآن كريم.
- **المقرئين:** قايمة مقرئين من mp3quran.net، مع **مفضلة** (نجمة دهبي) وفلتر "المفضلة فقط" — والمفضلة **محفوظة بشكل دائم** بـ `shared_preferences`، فبتفضل موجودة بعد إغلاق التطبيق.
- **راديو:** إذاعات قرآن لايف.
- **تفسير:** تفسير صوتي مع تنقّل بين السور.
- **روايات وفيديوهات:** عرض روايات مختلفة لنص القرآن، وقايمة فيديوهات.
- **تحديثات:** فحص تحديث عند البداية عن طريق Firebase Remote Config.

## التقنية

- Flutter + Dart (SDK `^3.8.0`)، BLoC/Cubit، Dio، `audioplayers` + `audio_service`.
- مصادر البيانات: `mp3quran.net/api/v3` (سور، راديو، روايات، تفسير، فيديوهات، مقرئين) و `api.alquran.cloud` (نص القرآن — تلاوة ar.alafasy).
- Firebase: Core + Analytics + Crashlytics + Remote Config — **موجودة أصلًا في الريبو** (`firebase_options.dart`)، ومفيش مشروع Firebase جديد مطلوب.
- `shared_preferences` (من 2.0.1) لحفظ مفضلة المقرئين بشكل دائم.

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
- **الـ package id الجديد:** `com.hsmsoftware.qurankareem` في كل المنصات (Android applicationId + namespace، و iOS/macOS bundle id، و Linux application id). اسم باكدج Dart (`moshaf_app`) زي ما هو.

- **Firebase بعد تغيير الـ package id (اتعمل 2026-12-03):** اتسجّل تطبيق Android جديد (`com.hsmsoftware.qurankareem`, App ID `1:779662642359:android:73ccd29028a7e760595132`) وتطبيق iOS جديد (نفس الـ bundle id, App ID `1:779662642359:ios:b18a33a84c243ca0595132`) في مشروع `qurankareem-7094c`، واتحذف التطبيقين القدام (`com.Dev.quranKareem` و `com.example.moshafApp`) — الحذف النهائي بعد 30 يوم. ملفات Firebase في الريبو اتجدّدت (`firebase_options.dart` و `google-services.json` و `GoogleService-Info.plist` — الأخير ماكانش موجود في الريبو أصلًا واتضاف دلوقتي مع ربطه في مشروع Xcode عشان يتضمّن في الـ bundle). كمان حساب `hussein.mohamed.software@gmail.com` بقى Owner على المشروع (الحساب التاني `husseinhtm99@gmail.com` لسه Owner ومتشالش).
- الروابط القديمة لريبو `Moshaf_App` و APK نسخة `v1.0.0` اتشالت من الـ README ده.

## الإصدار

**2.0.1+17** — تحويل كامل على 4 مراحل: أساس (https + Dio موحّد + حراسة null + dispose للمشغلات)، هوية Mushaf Night، فيتشرز البحث والمفضلة والمشاركة، وتنضيف وتوثيق — وبعدها حفظ المفضلة بشكل دائم بـ `shared_preferences`. وبعدها تغيير الـ package id لـ `com.hsmsoftware.qurankareem`.
