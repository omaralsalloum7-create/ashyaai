import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:ashyaai/data/models/product_model.dart';

// ─── مساعدات الاختبار (Test Helpers) ──────────────────────────────────────────
class FakeDocumentSnapshot extends Fake implements DocumentSnapshot {
  @override
  final String id;
  final Map<String, dynamic>? _data;
  FakeDocumentSnapshot(this.id, this._data);
  @override
  Map<String, dynamic>? data() => _data;
  @override
  bool get exists => _data != null;
}

/// دالة مساعدة لإنشاء كائن ProductModel ببيانات افتراضية قابلة للتعديل
ProductModel _makeProduct({
  String id = 'prod_123',
  String title = 'لابتوب ديل مستعمل',
  double price = 2500000,
  ProductCategory category = ProductCategory.electronics,
  ProductCondition condition = ProductCondition.used,
}) {
  return ProductModel(
    id: id,
    title: title,
    description: 'وصف تجريبي للمنتج',
    price: price,
    governorate: 'دمشق',
    category: category,
    condition: condition,
    images: const ['https://link.com/img.jpg'],
    isActive: true,
    isFeatured: false,
    createdAt: DateTime(2026, 5, 8),
    userId: 'user_456',
    phoneNumber: '0912345678',
  );
}

void main() {
  // ─── 1. اختبارات الـ Enums (Logic Tests) ──────────────────────────────────
  group('Enums — Unit Tests', () {
    test('ProductCondition: fromLabel يعيد القيمة الصحيحة أو الافتراضية', () {
      expect(ProductCondition.fromLabel('جديد'), ProductCondition.brandNew);
      expect(ProductCondition.fromLabel('غير معروف'), ProductCondition.used);
    });

    test('ProductCategory: من المفترض أن يعيد الرمز التعبيري الصحيح', () {
      const category = ProductCategory.electronics;
      expect(category.emoji, '💻');
      expect(ProductCategory.fromLabel('سيارات'), ProductCategory.cars);
    });
  });

  // ─── 2. اختبارات تنسيق البيانات (Formatting & Getters) ─────────────────────
  group('ProductModel — Formatting Tests', () {
    test('formattedPrice: ينسق الملايين بشكل صحيح (أكبر من 1,000,000)', () {
      final product = _makeProduct(price: 2500000);
      expect(product.formattedPrice, '2.5 مليون ل.س');
    });

    test('formattedPrice: ينسق الآلاف بشكل صحيح (أكبر من 1,000)', () {
      final product = _makeProduct(price: 450000);
      expect(product.formattedPrice, '450 ألف ل.س');
    });

    test('formattedPrice: لا يجب أن يقرب القيم المتوسطة للألف بشكل خاطئ (مثل 1500)', () {
      final product = _makeProduct(price: 1500);
      expect(product.formattedPrice, '1.5 ألف ل.س');
    });

    test('formattedPrice: يعرض السعر كاملاً إذا كان أقل من 1,000', () {
      final product = _makeProduct(price: 500);
      expect(product.formattedPrice, '500 ل.س');
    });

    test('firstImage: يعيد الصورة الأولى أو null إذا كانت القائمة فارغة', () {
      final productWithImg = _makeProduct();
      final productNoImg = productWithImg.copyWith(images: []);

      expect(productWithImg.firstImage, 'https://link.com/img.jpg');
      expect(productNoImg.firstImage, isNull);
    });
  });

  // ─── 3. اختبارات تحويل البيانات (Serialization) ─────────────────────────────
  group('ProductModel — Serialization (Firestore)', () {
    final fakeFirestore = FakeFirebaseFirestore();

    test('fromFirestore: يدعم الأسماء البديلة للحقول (Backwards Compatibility)',
        () async {
      // محاكاة وثيقة تحتوي على مسميات الحقول القديمة والجديدة
      final Map<String, dynamic> rawData = {
        'title': 'منتج قديم',
        'image_urls': ['url1'], // الاسم الجديد
        'is_active': false, // الاسم الجديد بنمط snake_case
        'created_at': Timestamp.now(),
        'user_id': 'u1',
        'phone_number': '0933',
      };

      final docRef = await fakeFirestore.collection('test').add(rawData);
      final snapshot = await docRef.get();

      final model = ProductModel.fromFirestore(snapshot);

      expect(model.title, 'منتج قديم');
      expect(model.images, ['url1']);
      expect(model.isActive, isFalse);
      expect(model.userId, 'u1');
    });

    test('fromFirestore: يدعم نمط camelCase (للرجوع للخلف)', () async {
      final Map<String, dynamic> rawData = {
        'title': 'منتج كاميل كيس',
        'images': ['url2'],
        'isActive': true,
        'createdAt': Timestamp.now(),
        'userId': 'u2',
        'phoneNumber': '0944',
      };

      final docRef = await fakeFirestore.collection('test').add(rawData);
      final snapshot = await docRef.get();

      final model = ProductModel.fromFirestore(snapshot);

      expect(model.title, 'منتج كاميل كيس');
      expect(model.images, ['url2']);
      expect(model.isActive, isTrue);
      expect(model.userId, 'u2');
      expect(model.phoneNumber, '0944');
    });

    test('fromFirestore: handles null/empty data correctly', () {
      final fakeDoc = FakeDocumentSnapshot('prod_empty', null);

      final product = ProductModel.fromFirestore(fakeDoc);

      expect(product.id, 'prod_empty');
      expect(product.title, isEmpty);
    });

    test('toMap: يحول الكائن إلى خريطة بيانات مطابقة لهيكل Firestore المعتمد',
        () {
      final product = _makeProduct();
      final map = product.toMap();

      expect(map['title'], product.title);
      expect(map['image_urls'], isA<List<String>>());
      expect(map['created_at'], isA<Timestamp>());
      expect(map['is_active'], isTrue);
    });
  });

  // ─── 4. اختبارات المقارنة والنسخ (Equality & CopyWith) ──────────────────────
  group('ProductModel — Object Methods', () {
    test('copyWith: يقوم بتحديث الحقول المحددة فقط ويحافظ على الباقي', () {
      final original = _makeProduct();
      final updated = original.copyWith(title: 'عنوان جديد', price: 99.0);

      expect(updated.title, 'عنوان جديد');
      expect(updated.price, 99.0);
      expect(updated.id, original.id); // لم يتغير
      expect(updated.governorate, original.governorate); // لم يتغير
    });

    test('Equality: كائنان بنفس البيانات يعتبران متساويين', () {
      final p1 = _makeProduct(id: 'abc', title: 'منتج 1');
      final p2 = _makeProduct(id: 'abc', title: 'منتج 1');

      expect(p1, equals(p2));
      expect(p1.hashCode, equals(p2.hashCode));
    });

    test('Equality: كائنان ببيانات مختلفة غير متساويين حتى لو تساوى الـ ID', () {
      final p1 = _makeProduct(id: 'abc', title: 'منتج 1');
      final p2 = _makeProduct(id: 'abc', title: 'منتج مختلف');

      expect(p1, isNot(equals(p2)));
    });
  });
}
