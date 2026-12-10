import 'package:firebase_core/firebase_core.dart';

const storeName = 'سوبر ماركت';
const storeTagline = 'كل احتياجاتك في مكان واحد';
const deliveryPhones = ['01000000000', '0100342000', '01003300000', '01000034000'];

// رابط صفحة التحميل على Firebase Hosting: بيتبني تلقائياً من اسم المشروع
String get appDownloadUrl => 'https://${Firebase.app().options.projectId}.web.app/download.html';
