import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/utils/image_compressor.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';
import 'add_ad_state.dart';

class AddAdCubit extends Cubit<AddAdState> {
  final ProductRepository _productRepository;

  AddAdCubit(this._productRepository) : super(const AddAdInitial());

  final ImagePicker _picker = ImagePicker();
  List<XFile> _images = [];

  List<XFile> get images => _images;

  // ─────────────────────────────────────────────────────────────
  // اختيار الصور
  // ─────────────────────────────────────────────────────────────
  Future<void> pickImages() async {
    try {
      final remaining = 5 - _images.length;
      if (remaining <= 0) return;

      final picked = await _picker.pickMultiImage(imageQuality: 90);
      if (picked.isEmpty) return;

      final toAdd = picked.take(remaining).toList();
      _images = [..._images, ...toAdd];
      emit(AddAdInitial(images: _images));
    } catch (_) {
      emit(AddAdError('فشل اختيار الصور', images: _images));
    }
  }

  // ─────────────────────────────────────────────────────────────
  // حذف صورة
  // ─────────────────────────────────────────────────────────────
  void removeImage(int index) {
    if (index < 0 || index >= _images.length) return;
    _images = List.from(_images)..removeAt(index);
    emit(AddAdInitial(images: _images));
  }

  // ─────────────────────────────────────────────────────────────
  // رفع الإعلان
  // ─────────────────────────────────────────────────────────────
  Future<void> uploadAd({
    required String title,
    required String description,
    required double price,
    required String governorate,
    required String category,
    required String condition,
    String? whatsappNumber,
  }) async {
    if (_images.isEmpty) {
      emit(AddAdError('يرجى إضافة صورة واحدة على الأقل', images: _images));
      return;
    }

    emit(const AddAdLoading());

    try {
      final user = FirebaseAuth.instance.currentUser;
      final userId = user?.uid ?? 'anonymous';
      final phone = user?.phoneNumber ?? whatsappNumber ?? '';

      final List<String> imageUrls = [];
      final storageRef = FirebaseStorage.instance.ref();
      final adId = _productRepository.getNewId();

      // رفع الصور مع تتبع التقدم
      for (int i = 0; i < _images.length; i++) {
        emit(AddAdUploading((i / _images.length)));

        final xFile = _images[i];
        final compressed = await ImageCompressor.compressXFile(xFile);

        final ref = storageRef.child('ads/$adId/image_$i.jpg');
        UploadTask task;

        if (compressed != null) {
          task = ref.putData(
            compressed,
            SettableMetadata(contentType: 'image/jpeg'),
          );
        } else {
          // إذا فشل الضغط، نرفع الملف الأصلي كـ bytes (متوافق مع الويب)
          final originalBytes = await xFile.readAsBytes();
          task = ref.putData(
            originalBytes,
            SettableMetadata(contentType: 'image/jpeg'),
          );
        }

        final snapshot = await task;
        final url = await snapshot.ref.getDownloadURL();
        imageUrls.add(url);
      }

      emit(const AddAdUploading(0.9));

      // إنشاء نموذج الإعلان
      final product = ProductModel(
        id: adId,
        title: title.trim(),
        description: description.trim(),
        price: price,
        governorate: governorate,
        category: ProductCategory.fromLabel(category),
        condition: ProductCondition.fromLabel(condition),
        images: imageUrls,
        isActive: true,
        isFeatured: false,
        createdAt: DateTime.now(),
        userId: userId,
        phoneNumber: phone.isNotEmpty ? phone : (whatsappNumber ?? ''),
      );

      // حفظ الإعلان في Firestore عبر الـ Repository
      await _productRepository.addProduct(product);

      _images = [];
      emit(const AddAdSuccess());
    } on FirebaseException catch (e) {
      emit(AddAdError(
        e.message ?? 'حدث خطأ أثناء نشر الإعلان',
        images: _images,
      ));
    } catch (e) {
      emit(AddAdError('حدث خطأ غير متوقع: $e', images: _images));
    }
  }

  // ─────────────────────────────────────────────────────────────
  // إعادة التهيئة
  // ─────────────────────────────────────────────────────────────
  void reset() {
    _images = [];
    emit(const AddAdInitial());
  }
}
