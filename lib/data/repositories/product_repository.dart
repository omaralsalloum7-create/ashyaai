import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/utils/error_handler.dart';
import '../models/product_model.dart';

class ProductRepository {
  final FirebaseFirestore _firestore;

  // ذاكرة مؤقتة بسيطة للصفحة الأولى
  final Map<String, (List<ProductModel>, DocumentSnapshot?, DateTime)> _cache =
      {};
  static const _cacheDuration = Duration(minutes: 5);

  ProductRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  /// جلب الإعلانات النشطة مع دعم التنقل (Pagination) والفلترة
  Future<(List<ProductModel>, DocumentSnapshot?)> getProducts({
    int limit = 10,
    DocumentSnapshot? lastDocument,
    String? governorate,
    String? category,
    bool forceRefresh = false,
  }) async {
    try {
      final cacheKey = '${governorate ?? 'all'}_${category ?? 'all'}';

      // استخدام الكاش فقط للصفحة الأولى وعند عدم طلب تحديث إجباري
      if (!forceRefresh &&
          lastDocument == null &&
          _cache.containsKey(cacheKey)) {
        final (cachedData, cachedDoc, timestamp) = _cache[cacheKey]!;
        if (DateTime.now().difference(timestamp) < _cacheDuration) {
          return (cachedData, cachedDoc);
        }
      }

      // استخدام is_active للتوافق مع البيانات القديمة والجديدة
      var query = _firestore
          .collection('ads')
          .where('is_active', isEqualTo: true);

      if (governorate != null && governorate != 'الكل') {
        query = query.where('governorate', isEqualTo: governorate);
      }

      if (category != null && category != 'الكل') {
        final cat = ProductCategory.fromLabel(category);
        // التوافق مع البيانات القديمة (Label) والجديدة (Name)
        query = query.where('category', whereIn: [cat.name, cat.label]);
      }

      query = query.orderBy('created_at', descending: true).limit(limit);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snap = await query.get(
        const GetOptions(source: Source.serverAndCache),
      );
      final products = snap.docs
          .map((d) => ProductModel.fromFirestore(d))
          .toList();
      final lastDoc = snap.docs.isNotEmpty ? snap.docs.last : null;

      // تحديث الكاش للصفحة الأولى فقط
      if (lastDocument == null) {
        _cache[cacheKey] = (products, lastDoc, DateTime.now());
      }

      return (products, lastDoc);
    } catch (e, stack) {
      throw ErrorHandler.handle(e, stack);
    }
  }

  Future<ProductModel?> getProductById(String id) async {
    try {
      final doc = await _firestore.collection('ads').doc(id).get();
      if (!doc.exists) return null;
      return ProductModel.fromFirestore(doc);
    } catch (e, stack) {
      throw ErrorHandler.handle(e, stack);
    }
  }

  /// توليد معرف فريد جديد
  String getNewId() => _firestore.collection('ads').doc().id;

  /// إضافة إعلان جديد
  Future<void> addProduct(ProductModel product) async {
    try {
      await _firestore.collection('ads').doc(product.id).set(product.toMap());
      _cache.clear();
    } catch (e, stack) {
      throw ErrorHandler.handle(e, stack);
    }
  }

  /// تحديث إعلان موجود
  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('ads').doc(id).update(data);
      _cache.clear();
    } catch (e, stack) {
      throw ErrorHandler.handle(e, stack);
    }
  }

  /// حذف إعلان
  Future<void> deleteProduct(String id) async {
    try {
      await _firestore.collection('ads').doc(id).delete();
      _cache.clear();
    } catch (e, stack) {
      throw ErrorHandler.handle(e, stack);
    }
  }
}
