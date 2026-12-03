import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cloudinary_service.dart';

class ProductService {
  static Future<String?> addProductWithImage({
    required String name,
    required double price,
  }) async {
    final picker = ImagePicker();
    final XFile? pickedImage = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedImage == null) {
      return null; // المستخدم ألغى اختيار الصورة
    }

    final File imageFile = File(pickedImage.path);

    // 1. رفع الصورة على Cloudinary والحصول على الرابط
    final String? imageUrl = await CloudinaryService.uploadImage(imageFile);
    if (imageUrl == null) {
      throw Exception('لم يتم الحصول على رابط الصورة من Cloudinary');
    }

    // 2. حفظ المنتج ورابط الصورة في Firestore
    final docRef = await FirebaseFirestore.instance.collection('products').add({
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }
}