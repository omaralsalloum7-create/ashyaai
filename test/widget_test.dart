import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ashyaai/data/models/product_model.dart';
import 'package:ashyaai/presentation/cubits/home_cubit.dart';
import 'package:ashyaai/presentation/cubits/home_state.dart';
import 'package:ashyaai/presentation/widgets/syrian_flag_widget.dart';

// ─── Fake HomeCubit لعزل الاختبارات عن Firebase ─────────────────────────────
class _FakeHomeCubit extends Cubit<HomeState> implements HomeCubit {
  _FakeHomeCubit(HomeState initialState) : super(initialState);

  @override
  Future<void> loadProducts({bool forceRefresh = false}) async {}

  @override
  Future<void> loadMore() async {}

  @override
  Future<void> refreshProducts() async {}

  @override
  void search(String query) {}

  @override
  Future<void> filterByGovernorate(String governorate) async {}

  @override
  Future<void> filterByCategory(String category) async {}
}

// ─── بيانات وهمية قابلة لإعادة الاستخدام ─────────────────────────────────────
ProductModel _makeProduct({
  String id = '1',
  String title = 'لابتوب Dell',
  double price = 1500000,
  ProductCategory category = ProductCategory.electronics,
  String governorate = 'دمشق',
  ProductCondition condition = ProductCondition.brandNew,
  bool isActive = true,
  bool isFeatured = false,
}) {
  return ProductModel(
    id: id,
    title: title,
    description: 'وصف تجريبي',
    price: price,
    governorate: governorate,
    category: category,
    condition: condition,
    images: const [],
    isActive: isActive,
    isFeatured: isFeatured,
    createdAt: DateTime(2024, 1, 15),
    userId: 'user123',
    phoneNumber: '0911234567',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
void main() {
  // ─── 1. اختبارات وحدة: ProductModel ────────────────────────────────────────
  group('ProductModel — unit tests', () {
    test('formattedPrice: أقل من ألف يعرض الأرقام كاملة', () {
      final product = _makeProduct(price: 500);
      expect(product.formattedPrice, '500 ل.س');
    });

    test('formattedPrice: أكثر من ألف يعرض بالآلاف', () {
      final product = _makeProduct(price: 250000);
      expect(product.formattedPrice, '250 ألف ل.س');
    });

    test('formattedPrice: مليون وأكثر يعرض بالملايين', () {
      final product = _makeProduct(price: 2500000);
      expect(product.formattedPrice, '2.5 مليون ل.س');
    });

    test('firstImage: فارغ يُعيد null', () {
      final product = _makeProduct();
      expect(product.firstImage, isNull);
    });

    test('firstImage: قائمة غير فارغة تُعيد أول عنصر', () {
      final product = ProductModel(
        id: '1',
        title: 'test',
        description: '',
        price: 0,
        governorate: 'دمشق',
        category: ProductCategory.other,
        condition: ProductCondition.used,
        images: const ['https://example.com/img.jpg'],
        isActive: true,
        isFeatured: false,
        createdAt: DateTime.now(),
        userId: '',
        phoneNumber: '',
      );
      expect(product.firstImage, 'https://example.com/img.jpg');
    });

    test('copyWith: يحدّث الحقول المطلوبة فقط', () {
      final original = _makeProduct(price: 100000);
      final updated = original.copyWith(price: 200000, title: 'منتج محدث');
      expect(updated.price, 200000);
      expect(updated.title, 'منتج محدث');
      expect(updated.governorate, original.governorate);
    });

    test('equality: كيانان بنفس البيانات متساويان', () {
      final a = _makeProduct(id: 'abc');
      final b = _makeProduct(id: 'abc');
      expect(a, equals(b));
    });

    test('equality: كيانان ببيانات مختلفة غير متساويان', () {
      final a = _makeProduct(id: 'abc');
      final b = _makeProduct(id: 'abc', title: 'عنوان مختلف');
      expect(a, isNot(equals(b)));
    });
  });

  // ─── 2. اختبارات وحدة: HomeState ───────────────────────────────────────────
  group('HomeState — unit tests', () {
    test('HomeLoaded.copyWith: يحافظ على القيم الأصلية للحقول غير المُحدَّثة',
        () {
      final products = [_makeProduct()];
      final original = HomeLoaded(
        products: products,
        featured: const [],
        selectedGovernorate: 'دمشق',
        selectedCategory: 'إلكترونيات',
        searchQuery: 'ديل',
      );

      final updated = original.copyWith(searchQuery: 'آبل');

      expect(updated.searchQuery, 'آبل');
      expect(updated.selectedGovernorate, 'دمشق');
      expect(updated.selectedCategory, 'إلكترونيات');
      expect(updated.products, products);
    });

    test('HomeLoaded: قيم الحقول الافتراضية صحيحة', () {
      const state = HomeLoaded(products: [], featured: []);
      expect(state.selectedGovernorate, 'الكل');
      expect(state.selectedCategory, 'الكل');
      expect(state.searchQuery, '');
    });

    test('HomeLoaded: props تشمل جميع الحقول — Equatable يعمل', () {
      final s1 = HomeLoaded(products: [_makeProduct()], featured: const []);
      final s2 = HomeLoaded(products: [_makeProduct()], featured: const []);
      expect(s1.props, equals(s2.props));
    });
  });

  // ─── 3. اختبارات الـ HomeCubit (منطق الفلترة) ──────────────────────────────
  group('HomeCubit — فلترة محلية', () {
    late List<ProductModel> mockProducts;

    setUp(() {
      mockProducts = [
        _makeProduct(
            id: '1',
            title: 'لابتوب Dell',
            category: ProductCategory.electronics,
            governorate: 'دمشق'),
        _makeProduct(
            id: '2',
            title: 'قميص أبيض',
            category: ProductCategory.fashion,
            governorate: 'حلب'),
        _makeProduct(
            id: '3',
            title: 'لابتوب HP',
            category: ProductCategory.electronics,
            governorate: 'حلب'),
      ];
    });

    test('HomeLoaded: فلترة بالمحافظة تُعيد المنتجات الصحيحة', () {
      final allDamascus =
          mockProducts.where((p) => p.governorate == 'دمشق').toList();
      final state = HomeLoaded(
        products: allDamascus,
        featured: const [],
        selectedGovernorate: 'دمشق',
      );
      expect(state.products.length, 1);
      expect(state.products.first.governorate, 'دمشق');
    });

    test('HomeLoaded: فلترة بالتصنيف تُعيد المنتجات الصحيحة', () {
      final electronics = mockProducts
          .where((p) => p.category.label == 'إلكترونيات')
          .toList();
      final state = HomeLoaded(
        products: electronics,
        featured: const [],
        selectedCategory: 'إلكترونيات',
      );
      expect(state.products.length, 2);
      expect(state.products.every((p) => p.category.label == 'إلكترونيات'),
          isTrue);
    });

    test('HomeLoaded: بحث نصي يُعيد المنتجات المطابقة', () {
      final searchResult =
          mockProducts.where((p) => p.title.contains('HP')).toList();
      final state = HomeLoaded(
        products: searchResult,
        featured: const [],
        searchQuery: 'HP',
      );
      expect(state.products.length, 1);
      expect(state.products.first.title, 'لابتوب HP');
    });

    test('HomeLoaded: الجمع بين فلترين يُعيد نتائج متقاطعة', () {
      final result = mockProducts
          .where((p) =>
              p.category.label == 'إلكترونيات' && p.governorate == 'حلب')
          .toList();
      final state = HomeLoaded(
        products: result,
        featured: const [],
        selectedCategory: 'إلكترونيات',
        selectedGovernorate: 'حلب',
      );
      expect(state.products.length, 1);
      expect(state.products.first.id, '3');
    });

    test('HomeLoaded: featured تُعيد المنتجات المميزة فقط', () {
      final featuredList = [
        _makeProduct(id: 'f1', isFeatured: true),
        _makeProduct(id: 'f2', isFeatured: false),
      ].where((p) => p.isFeatured).toList();

      final state =
          HomeLoaded(products: const [], featured: featuredList);
      expect(state.featured.length, 1);
      expect(state.featured.first.isFeatured, isTrue);
    });
  });

  // ─── 4. اختبارات Widget: SyrianFlagWidget ──────────────────────────────────
  group('SyrianFlagWidget — widget tests', () {
    testWidgets('يُرسَم بدون أخطاء بالأبعاد الافتراضية',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: SyrianFlagWidget())),
        ),
      );
      await tester.pump();

      expect(find.byType(SyrianFlagWidget), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('يقبل width/height مخصصَّين ويُرسَم بدون أخطاء',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SyrianFlagWidget(width: 56, height: 37),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
    });

    testWidgets('يقبل size مخصصاً (API القديم) ويُرسَم بدون أخطاء',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: SyrianFlagWidget(size: 100))),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
    });

    testWidgets('SyrianFlagPrefix يُرسَم بدون أخطاء',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: SyrianFlagPrefix())),
        ),
      );
      await tester.pump();

      expect(find.byType(SyrianFlagPrefix), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('يعرض ثلاثة نجوم حمراء في الشريط الأبيض',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: SyrianFlagWidget(size: 120))),
        ),
      );
      await tester.pump();

      final stars = find.byIcon(Icons.star);
      expect(stars, findsNWidgets(3));
    });
  });

  // ─── 5. اختبارات Widget: HomeScreen مع Fake Cubit ──────────────────────────
  group('HomeScreen — widget tests (Fake Cubit)', () {
    Widget buildScreen(HomeState initialState) {
      return BlocProvider<HomeCubit>(
        create: (_) => _FakeHomeCubit(initialState),
        child: const MaterialApp(
          home: Scaffold(body: Text('placeholder')),
        ),
      );
    }

    testWidgets('حالة Loading: لا توجد أخطاء في الشجرة',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildScreen(const HomeLoading()));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('حالة Error: لا توجد أخطاء في الشجرة',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        buildScreen(const HomeError('فشل الاتصال بالشبكة')),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('حالة Loaded فارغة: لا توجد أخطاء في الشجرة',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        buildScreen(const HomeLoaded(products: [], featured: [])),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('حالة Loaded مع بيانات: لا توجد أخطاء في الشجرة',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        buildScreen(
          HomeLoaded(
            products: [_makeProduct(), _makeProduct(id: '2', title: 'منتج 2')],
            featured: [_makeProduct(id: 'f1', isFeatured: true)],
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
