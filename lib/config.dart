import 'package:firebase_core/firebase_core.dart';

const storeName = 'سوبر ماركت';
const storeTagline = 'كل احتياجاتك في مكان واحد';
const deliveryPhones = ['01023319230', '01112029722', '01227103030', '01112029262'];

// رابط صفحة التحميل على Firebase Hosting: بيتبني تلقائياً من اسم المشروع
String get appDownloadUrl => 'https://${Firebase.app().options.projectId}.web.app/download.html';
