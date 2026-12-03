# تطبيق سوبر ماركت البان طبيعي (Flutter + Firebase)

## التشغيل لأول مرة
1. ثبّت Flutter ثم داخل مجلد المشروع شغّل:  `flutter create . --platforms=android,ios,web`
2. أنشئ مشروع في Firebase Console وفعّل: Authentication (Email/Password) – Firestore – Storage
3. `dart pub global activate flutterfire_cli` ثم `flutterfire configure`  (بيولّد firebase_options.dart)
4. انسخ محتوى firestore.rules و storage.rules في الكونسول (أو `firebase deploy --only firestore:rules,storage`)
5. `flutter pub get` ثم `flutter run`

## إنشاء حساب الأدمن (مرة واحدة)
- سجّل حساب عادي من التطبيق
- في Firestore > users > (uid بتاعك) غيّر الحقل role من customer إلى admin
- هيظهر لك أيقونة لوحة التحكم في الشاشة الرئيسية

## بعد كده
- من لوحة التحكم: ضيف أقسام جديدة، منتجات، صور، أسعار، كميات، وتابع الطلبات وغيّر حالتها
- غيّر appDownloadUrl في lib/config.dart لرابط التحميل الفعلي عشان الباركود يشاور عليه
- نشر الويب: `flutter build web` ثم `firebase deploy --only hosting`
- Android إعداد الكاميرا للباركود: minSdkVersion 21 على الأقل
